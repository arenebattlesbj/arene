import {
  BadRequestException,
  ConflictException,
  Injectable,
  NotFoundException,
  ServiceUnavailableException,
} from "@nestjs/common";
import { MediaService } from "../media/media.service.ts";
import { BlocksService } from "../moderation/blocks.service.ts";
import type { ReportTargetType } from "../moderation/moderation.ts";
import { NotificationsService } from "../notifications/push-sender.ts";
import { ProfilesService } from "../profiles/profiles.service.ts";
import type { DatabaseTransaction } from "../db/database.ts";
import {
  MAX_POST_MEDIA,
  MAX_POST_PAGE_SIZE,
  MAX_POST_TEXT_LENGTH,
  decodeContentCursor,
  encodeContentCursor,
  isContentVisible,
  isValidPostKind,
  isValidPostContent,
  isValidStoryReaction,
  isValidVisibility,
  type ContentCursor,
  type PostKind,
  type PostVisibility,
} from "./posts.ts";
import { contientMotInterdit } from "./mots-interdits.ts";
import { PostsRepository, type CommentRecord, type PostRecord, type StoryRecord } from "./posts.repository.ts";

const MAX_IDEMPOTENCY_KEY_LENGTH = 128;
const MAX_COMMENT_LENGTH = 500;
const MAX_MODERATION_REASON_LENGTH = 500;

@Injectable()
export class PostsService {
  private readonly repository: PostsRepository;
  private readonly media: MediaService;
  private readonly profiles: ProfilesService;
  private readonly blocks: BlocksService;
  private readonly notifications: NotificationsService;

  constructor(
    repository: PostsRepository,
    media: MediaService,
    profiles: ProfilesService,
    blocks: BlocksService,
    notifications: NotificationsService,
  ) {
    this.repository = repository;
    this.media = media;
    this.profiles = profiles;
    this.blocks = blocks;
    this.notifications = notifications;
  }

  async createPost(ownerId: string, keyInput: string | undefined, input: {
    body: string | null;
    visibility: string;
    mediaIds: string[];
    kind?: string;
  }) {
    const key = requireIdempotencyKey(keyInput);
    const body = input.body?.trim() || null;
    if (!isValidPostContent(body, input.mediaIds)) {
      throw new BadRequestException(`Une publication exige du texte ou un média, avec ${MAX_POST_TEXT_LENGTH} caractères et ${MAX_POST_MEDIA} médias au maximum.`);
    }
    const visibility = requireVisibility(input.visibility);
    const kind = input.kind ?? "normal";
    if (!isValidPostKind(kind)) throw new BadRequestException("Le type de publication est invalide.");
    if (kind !== "normal") {
      const profile = await this.profiles.getProfile(ownerId, ownerId);
      const profileMediaId = kind === "avatar_update"
        ? profile.avatarMediaId
        : profile.coverMediaId;
      if (input.mediaIds.length !== 1 || input.mediaIds[0] !== profileMediaId) {
        throw new BadRequestException("Le média ne correspond pas à la photo actuelle du profil.");
      }
    }
    await this.media.requireApprovedOwned(ownerId, input.mediaIds);
    const status = body && contientMotInterdit(body) ? "pending_moderation" : "published";
    const post = await this.repository.createPost({
      ownerId,
      key,
      body,
      visibility,
      mediaIds: input.mediaIds,
      kind,
      status,
    });
    return (await this.withPostMedia([post], ownerId))[0];
  }

  async feed(
    viewerId: string | null,
    cursorInput: string | undefined,
    limitInput: number,
    ownerId: string | undefined,
    followedOnly = false,
    trending = false,
    forYou = false,
    snapshotAt?: Date,
  ) {
    const cursor = decodeContentCursor(cursorInput);
    if (cursorInput && !cursor) throw new BadRequestException("Le curseur de pagination est invalide.");
    const limit = pageSize(limitInput);
    const [following, excludedOwnerIds] = viewerId
      ? await Promise.all([this.profiles.followingIds(viewerId), this.blocks.blockedIds(viewerId)])
      : [[], []];
    const rows = await this.repository.feed(
      viewerId,
      following,
      ownerId ?? null,
      excludedOwnerIds,
      cursor,
      limit,
      followedOnly,
      trending,
      forYou,
      snapshotAt,
    );
    const hasMore = rows.length > limit;
    const items = await this.withPostMedia(rows.slice(0, limit), viewerId);
    const last = rows[Math.min(rows.length, limit) - 1];
    return {
      items,
      nextCursor: !trending && hasMore && last
        ? encodeContentCursor({
            createdAt: last.createdAt,
            id: last.id,
            ...(last.feedRank === undefined ? {} : { feedRank: last.feedRank }),
            ...(last.rankingScore === undefined ? {} : { feedScore: last.rankingScore }),
          })
        : null,
    };
  }

  async trendingHashtags(viewerId: string | null) {
    const [following, excluded] = viewerId
      ? await Promise.all([
          this.profiles.followingIds(viewerId),
          this.blocks.blockedIds(viewerId),
        ])
      : [[], []];
    return this.repository.trendingHashtags(following, excluded);
  }

  async countNewPosts(viewerId: string, afterInput: string | undefined) {
    if (!afterInput) throw new BadRequestException("La date de référence est requise.");
    const after = new Date(afterInput);
    if (!Number.isFinite(after.getTime())) throw new BadRequestException("La date de référence est invalide.");
    const [following, excludedOwnerIds] = await Promise.all([
      this.profiles.followingIds(viewerId),
      this.blocks.blockedIds(viewerId),
    ]);
    return { count: await this.repository.countNewPosts(viewerId, following, excludedOwnerIds, after) };
  }

  async recordFeedViews(viewerId: string, postIds: string[]) {
    if (
      postIds.length > 50 ||
      postIds.some((id) => !/^[0-9a-f]{8}-[0-9a-f]{4}-[1-8][0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$/iu.test(id))
    ) {
      throw new BadRequestException("La liste des publications vues est invalide.");
    }
    const [following, excludedOwnerIds] = await Promise.all([
      this.profiles.followingIds(viewerId),
      this.blocks.blockedIds(viewerId),
    ]);
    await this.repository.recordFeedViews(viewerId, [...new Set(postIds)], following, excludedOwnerIds);
    return { recorded: postIds.length };
  }

  async saved(viewerId: string, cursorInput: string | undefined, limitInput: number) {
    const cursor = decodeContentCursor(cursorInput);
    if (cursorInput && !cursor) throw new BadRequestException("Le curseur de pagination est invalide.");
    const limit = pageSize(limitInput);
    const [following, excludedOwnerIds] = await Promise.all([
      this.profiles.followingIds(viewerId),
      this.blocks.blockedIds(viewerId),
    ]);
    const rows = await this.repository.saved(viewerId, following, excludedOwnerIds, cursor, limit);
    const hasMore = rows.length > limit;
    const items = await this.withPostMedia(rows.slice(0, limit), viewerId);
    const last = rows[Math.min(rows.length, limit) - 1];
    return { items, nextCursor: hasMore && last ? encodeContentCursor({ createdAt: last.createdAt, id: last.id }) : null };
  }

  async getPost(viewerId: string, id: string) {
    const post = await this.repository.post(id, viewerId);
    if (
      !post ||
      post.status !== "published" ||
      (viewerId !== post.ownerId && (await this.blocks.areBlocked(viewerId, post.ownerId))) ||
      !(await this.canSee(viewerId, post.ownerId, post.visibility))
    ) {
      throw new NotFoundException("Cette publication est introuvable.");
    }
    return (await this.withPostMedia([post], viewerId))[0];
  }

  async withdrawPost(ownerId: string, id: string) {
    await this.repository.withdrawPost(ownerId, id);
    return { postId: id, status: "withdrawn" as const };
  }

  async like(viewerId: string, postId: string, liked: boolean) {
    await this.getPost(viewerId, postId);
    if (liked) await this.repository.like(postId, viewerId);
    else await this.repository.unlike(postId, viewerId);
    const post = await this.repository.post(postId, viewerId);
    if (!post) throw new NotFoundException("Cette publication est introuvable.");
    return { postId, liked: post.liked, likeCount: post.likeCount };
  }

  async save(viewerId: string, postId: string, saved: boolean) {
    await this.getPost(viewerId, postId);
    if (saved) await this.repository.save(postId, viewerId);
    else await this.repository.unsave(postId, viewerId);
    const post = await this.repository.post(postId, viewerId);
    if (!post) throw new NotFoundException("Cette publication est introuvable.");
    return { postId, saved: post.saved };
  }

  async createComment(viewerId: string, postId: string, keyInput: string | undefined, bodyInput: string, parentInput: string | null = null) {
    const key = requireIdempotencyKey(keyInput);
    const body = bodyInput.trim();
    if (body.length < 1 || body.length > MAX_COMMENT_LENGTH) {
      throw new BadRequestException(`Un commentaire doit contenir de 1 à ${MAX_COMMENT_LENGTH} caractères.`);
    }
    const post = await this.getPost(viewerId, postId);
    if (!post) throw new NotFoundException("Cette publication est introuvable.");
    let parentId: string | null = null;
    let parentAuthorId: string | null = null;
    let finalBody = body;
    if (parentInput) {
      const parent = await this.repository.resolveCommentParent(postId, parentInput);
      if (!parent) throw new NotFoundException("Ce commentaire est introuvable.");
      parentId = parent.originId;
      parentAuthorId = parent.authorId;
      if (!body.startsWith("@")) finalBody = `@${parent.authorName} ${body}`;
    }
    const status = contientMotInterdit(finalBody) ? "pending_moderation" : "published";
    const comment = await this.repository.createComment({ postId, userId: viewerId, key, body: finalBody, status, parentId });
    if (comment.status === "published") {
      const recipientId = parentAuthorId ?? (post.ownerId !== viewerId ? post.ownerId : null);
      if (recipientId && recipientId !== viewerId) {
        await this.notifications.notify({
          recipientId,
          sourceUserId: viewerId,
          eventKey: `comment:${comment.id}`,
          category: "comment",
          title: parentAuthorId ? "Réponse à ton commentaire" : "Nouveau commentaire",
          body: parentAuthorId ? "Quelqu’un a répondu à ton commentaire." : "Quelqu’un a commenté ta publication.",
          routeType: "post",
          routeId: postId,
        });
      }
    }
    const [item] = await this.withCommentAvatars([comment], viewerId);
    return item;
  }

  async comments(viewerId: string, postId: string, cursorInput: string | undefined, limitInput: number) {
    await this.getPost(viewerId, postId);
    const cursor = decodeContentCursor(cursorInput);
    if (cursorInput && !cursor) throw new BadRequestException("Le curseur de pagination est invalide.");
    const limit = pageSize(limitInput);
    const rows = await this.repository.comments(
      postId,
      viewerId,
      await this.blocks.blockedIds(viewerId),
      cursor,
      limit,
    );
    const hasMore = rows.length > limit;
    const items = await this.withCommentAvatars(rows.slice(0, limit), viewerId);
    const last = items.at(-1);
    return {
      items,
      nextCursor: hasMore && last ? encodeContentCursor({ createdAt: last.createdAt, id: last.id }) : null,
    };
  }

  async commentReplies(viewerId: string, parentId: string, cursorInput: string | undefined, limitInput: number) {
    const context = await this.repository.commentContext(parentId);
    if (!context) throw new NotFoundException("Ce commentaire est introuvable.");
    await this.getPost(viewerId, context.postId);
    const cursor = decodeContentCursor(cursorInput);
    if (cursorInput && !cursor) throw new BadRequestException("Le curseur de pagination est invalide.");
    const limit = pageSize(limitInput);
    const rows = await this.repository.commentReplies(context.postId, viewerId, parentId, await this.blocks.blockedIds(viewerId), cursor, limit);
    const items = await this.withCommentAvatars(rows.slice(0, limit), viewerId);
    const last = items.at(-1);
    return { items, nextCursor: rows.length > limit && last ? encodeContentCursor({ createdAt: last.createdAt, id: last.id }) : null };
  }

  async likeComment(userId: string, commentId: string, liked: boolean) {
    const result = await this.repository.likeComment(commentId, userId, liked);
    if (liked) {
      const context = await this.repository.commentContext(commentId);
      if (context && context.authorId !== userId) {
        await this.notifications.notify({
          recipientId: context.authorId,
          sourceUserId: userId,
          eventKey: `comment-like:${commentId}:${userId}`,
          category: "comment",
          title: "Ton commentaire a été aimé",
          body: "Quelqu’un a aimé ton commentaire.",
          routeType: "post",
          routeId: context.postId,
        });
      }
    }
    return result;
  }

  async pinComment(userId: string, commentId: string, pinned: boolean) {
    return this.repository.pinComment(userId, commentId, pinned);
  }

  async withdrawComment(userId: string, commentId: string) {
    await this.repository.withdrawComment(userId, commentId);
    return { commentId, status: "withdrawn" as const };
  }

  async createStory(ownerId: string, keyInput: string | undefined, visibilityInput: string, mediaIds: string[]) {
    const key = requireIdempotencyKey(keyInput);
    const visibility = requireVisibility(visibilityInput);
    if (mediaIds.length < 1 || mediaIds.length > MAX_POST_MEDIA || new Set(mediaIds).size !== mediaIds.length) {
      throw new BadRequestException(`Une story exige de 1 à ${MAX_POST_MEDIA} médias différents.`);
    }
    await this.media.requireApprovedOwned(ownerId, mediaIds);
    const story = await this.repository.createStory({ ownerId, key, visibility, mediaIds });
    return (await this.withStoryMedia([story], ownerId))[0];
  }

  async stories(
    viewerId: string,
    cursorInput: string | undefined,
    limitInput: number,
    followingOnly = false,
  ) {
    const cursor = decodeContentCursor(cursorInput);
    if (cursorInput && !cursor) throw new BadRequestException("Le curseur de pagination est invalide.");
    const limit = pageSize(limitInput);
    const [following, excludedOwnerIds] = await Promise.all([
      this.profiles.followingIds(viewerId),
      this.blocks.blockedIds(viewerId),
    ]);
    const rows = await this.repository.stories(
      viewerId,
      following,
      excludedOwnerIds,
      cursor,
      limit,
      followingOnly,
    );
    const hasMore = rows.length > limit;
    const items = await this.withStoryMedia(rows.slice(0, limit), viewerId);
    const last = rows[Math.min(rows.length, limit) - 1];
    return { items, nextCursor: hasMore && last ? encodeContentCursor({ createdAt: last.createdAt, id: last.id }) : null };
  }

  async story(viewerId: string, id: string) {
    const story = await this.repository.story(id, viewerId);
    if (
      !story ||
      story.status !== "published" ||
      (viewerId !== story.ownerId && (await this.blocks.areBlocked(viewerId, story.ownerId))) ||
      !(await this.canSee(viewerId, story.ownerId, story.visibility))
    ) {
      throw new NotFoundException("Cette story est introuvable ou expirée.");
    }
    return (await this.withStoryMedia([story], viewerId))[0];
  }

  async viewStory(viewerId: string, id: string) {
    await this.story(viewerId, id);
    await this.repository.viewStory(id, viewerId);
    return { storyId: id, viewed: true };
  }

  async reactToStory(viewerId: string, id: string, reaction: string) {
    if (!isValidStoryReaction(reaction)) throw new BadRequestException("Cette réaction rapide n’est pas autorisée.");
    await this.story(viewerId, id);
    await this.repository.reactToStory(id, viewerId, reaction);
    return { storyId: id, reaction };
  }

  async withdrawStory(ownerId: string, id: string) {
    await this.repository.withdrawStory(ownerId, id);
    return { storyId: id, status: "withdrawn" as const };
  }

  async moderationPage(kind: "posts" | "stories" | "comments", cursorInput: string | undefined, limitInput: number) {
    const cursor = decodeContentCursor(cursorInput);
    if (cursorInput && !cursor) throw new BadRequestException("Le curseur de pagination est invalide.");
    const limit = pageSize(limitInput);
    if (kind === "posts") {
      const rows = await this.repository.moderationPosts(cursor, limit);
      const result = pageResult(rows, limit);
      return { ...result, items: await this.withPostMedia(result.items) };
    }
    if (kind === "stories") {
      const rows = await this.repository.moderationStories(cursor, limit);
      const result = pageResult(rows, limit);
      return { ...result, items: await this.withStoryMedia(result.items) };
    }
    const rows = await this.repository.moderationComments(cursor, limit);
    const result = pageResult(rows, limit);
    return {
      ...result,
      items: result.items.map(({ avatarMediaId: _avatarMediaId, ...comment }) => comment),
    };
  }

  async moderate(kind: "posts" | "stories" | "comments", id: string, approved: boolean, reasonInput: string | undefined, moderatorId: string) {
    const reason = reasonInput?.trim() || null;
    if (!approved && (!reason || reason.length > MAX_MODERATION_REASON_LENGTH)) {
      throw new BadRequestException("Un motif de refus de 1 à 500 caractères est requis.");
    }

    if (approved && reason) throw new BadRequestException("Un motif est uniquement requis pour un refus.");
    if (kind === "posts") {
      const post = await this.repository.moderationPost(id);
      if (!post) throw new ConflictException("Cette publication n’attend pas une décision.");
      await this.media.requireApprovedOwned(post.ownerId, post.mediaIds);
      await this.repository.moderatePost(id, approved, reason, moderatorId);
      await this.notifications.notify({
        recipientId: post.ownerId,
        sourceUserId: moderatorId,
        eventKey: `moderation:post:${id}`,
        category: "moderation",
        title: approved ? "Publication approuvée" : "Publication refusée",
        body: approved ? "Ta publication est en ligne." : `Ta publication n'a pas été acceptée : ${reason ?? "Motif non précisé."}`,
        routeType: approved ? "post" : "moderation",
        routeId: approved ? id : `post:${id}`,
      });
      return { id, status: approved ? "published" : "rejected" };
    }
    if (kind === "stories") {
      const story = await this.repository.moderationStory(id);
      if (!story) throw new ConflictException("Cette story n’attend pas une décision.");
      await this.media.requireApprovedOwned(story.ownerId, story.mediaIds);
      await this.repository.moderateStory(id, approved, reason, moderatorId);
      await this.notifications.notify({
        recipientId: story.ownerId,
        sourceUserId: moderatorId,
        eventKey: `moderation:story:${id}`,
        category: "moderation",
        title: approved ? "Story approuvée" : "Story refusée",
        body: approved ? "Ta story est en ligne." : `Ta story n'a pas été acceptée : ${reason ?? "Motif non précisé."}`,
        routeType: approved ? "story" : "moderation",
        routeId: approved ? id : `story:${id}`,
      });
      return { id, status: approved ? "published" : "rejected" };
    }
    await this.repository.transaction(async (tx) => {
      const comment = await this.repository.moderateCommentInTransaction(
        tx,
        id,
        approved,
        reason,
        moderatorId,
      );
      if (approved && comment.ownerId !== comment.userId) {
        await this.notifications.notifyInTransaction(tx, {
          recipientId: comment.ownerId,
          sourceUserId: comment.userId,
          eventKey: `comment:${id}`,
          category: "comment",
          title: "Nouveau commentaire",
          body: "Quelqu’un a commenté ta publication.",
          routeType: "post",
          routeId: comment.postId,
        });
      }
    });
    return { id, status: approved ? "published" : "rejected" };
  }

  reportTargetExists(targetType: ReportTargetType, targetId: string): Promise<boolean> {
    if (targetType === "account") return Promise.resolve(false);
    return this.repository.reportTargetExists(targetType, targetId);
  }

  setModerationVisibilityInTransaction(
    tx: DatabaseTransaction,
    targetType: Exclude<ReportTargetType, "account">,
    targetId: string,
    hidden: boolean,
  ): Promise<void> {
    return this.repository.setModerationVisibility(tx, targetType, targetId, hidden);
  }

  private async canSee(viewerId: string, ownerId: string, visibility: PostVisibility): Promise<boolean> {
    if (ownerId === viewerId) return true;
    if (visibility === "public") return isContentVisible("published", visibility, false);
    return isContentVisible("published", visibility, await this.profiles.isFollowing(viewerId, ownerId));
  }

  private async withPostMedia(rows: PostRecord[], viewerId: string | null = null) {
    const approvedRows = rows.filter((row) => row.status !== "pending_moderation");
    const pendingRows = rows.filter((row) => row.status === "pending_moderation");
    const approvedIds = [...new Set(approvedRows.flatMap((row) => row.mediaIds))];
    const [approved, pending] = await Promise.all([
      this.media.approvedVariants(approvedIds),
      Promise.all(
        pendingRows.map((row) => this.media.ownedVariants(row.ownerId, row.mediaIds)),
      ),
    ]);
    const media = [...approved, ...pending.flatMap((assets) => assets)];
    if (media.some((asset) => asset === null)) {
      throw new ServiceUnavailableException("Un média en attente de modération n’est plus disponible.");
    }
    const availableMedia = media.filter(
      (asset): asset is NonNullable<typeof asset> => asset !== null,
    );
    const byId = new Map(availableMedia.map((item) => [item.mediaId, item]));
    const avatarByUser = await this.resolveAvatarUrls(
      rows.map((row) => ({ userId: row.ownerId, mediaId: row.ownerAvatarMediaId })),
      viewerId,
    );
    return rows.map(({ ownerAvatarMediaId: _ownerAvatarMediaId, ...row }) => ({
      ...row,
      ownerAvatarUrl: avatarByUser.get(row.ownerId) ?? null,
      media: row.mediaIds.map((id) => requiredMedia(byId, id)),
    }));
  }

  private async withStoryMedia(rows: StoryRecord[], viewerId: string | null = null) {
    const mediaIds = [...new Set(rows.flatMap((row) => row.mediaIds))];
    const media = await this.media.approvedVariants(mediaIds);
    const byId = new Map(media.map((item) => [item.mediaId, item]));
    const avatarByUser = await this.resolveAvatarUrls(
      rows.map((row) => ({ userId: row.ownerId, mediaId: row.ownerAvatarMediaId })),
      viewerId,
    );
    return rows.map(({ ownerAvatarMediaId: _ownerAvatarMediaId, ...row }) => ({
      ...row,
      ownerAvatarUrl: avatarByUser.get(row.ownerId) ?? null,
      media: row.mediaIds.map((id) => requiredMedia(byId, id)),
    }));
  }

  private async withCommentAvatars(rows: CommentRecord[], viewerId: string) {
    const avatarByUser = await this.resolveAvatarUrls(
      rows.map((row) => ({ userId: row.userId, mediaId: row.avatarMediaId })),
      viewerId,
    );
    return rows.map(({ avatarMediaId: _avatarMediaId, ...row }) => ({
      ...row,
      avatarUrl: avatarByUser.get(row.userId) ?? null,
    }));
  }

  private async resolveAvatarUrls(
    entries: { userId: string; mediaId: string | null }[],
    viewerId: string | null,
  ) {
    const approvedIds = [...new Set(
      entries
        .filter((entry): entry is { userId: string; mediaId: string } =>
          entry.mediaId !== null && entry.userId !== viewerId,
        )
        .map((entry) => entry.mediaId),
    )];
    const ownedIds = [...new Set(
      entries
        .filter((entry): entry is { userId: string; mediaId: string } =>
          entry.mediaId !== null && entry.userId === viewerId,
        )
        .map((entry) => entry.mediaId),
    )];
    const [approved, owned] = await Promise.all([
      approvedIds.length ? this.media.displayVariants(approvedIds) : [],
      viewerId && ownedIds.length
        ? this.media.ownedVariants(viewerId, ownedIds)
        : [],
    ]);
    const variantsById = new Map<string, string>();
    for (const variant of [...approved, ...owned]) {
      if (variant?.variants.image) variantsById.set(variant.mediaId, variant.variants.image);
    }
    return new Map(
      entries.map((entry) => [
        entry.userId,
        entry.mediaId ? variantsById.get(entry.mediaId) ?? null : null,
      ]),
    );
  }
}

function requireIdempotencyKey(input: string | undefined): string {
  const key = input?.trim() ?? "";
  if (key.length < 8 || key.length > MAX_IDEMPOTENCY_KEY_LENGTH) {
    throw new BadRequestException("La clé d’idempotence doit contenir de 8 à 128 caractères.");
  }
  return key;
}

function requireVisibility(input: string): PostVisibility {
  if (!isValidVisibility(input)) throw new BadRequestException("La visibilité doit être public ou abonnés.");
  return input;
}

function pageSize(input: number): number {
  if (!Number.isInteger(input) || input < 1) throw new BadRequestException("La taille de page doit être positive.");
  return Math.min(input, MAX_POST_PAGE_SIZE);
}

function pageResult<T extends { id: string; createdAt: Date }>(rows: T[], limit: number) {
  const hasMore = rows.length > limit;
  const items = rows.slice(0, limit);
  const last = items.at(-1);
  return {
    items,
    nextCursor: hasMore && last ? encodeContentCursor({ createdAt: last.createdAt, id: last.id }) : null,
  };
}

function requiredMedia<T>(byId: Map<string, T>, id: string): T {
  const media = byId.get(id);
  if (!media) throw new ServiceUnavailableException("Un média approuvé n’est plus disponible.");
  return media;
}

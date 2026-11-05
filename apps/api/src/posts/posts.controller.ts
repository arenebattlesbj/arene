import {
  Body,
  BadRequestException,
  Controller,
  DefaultValuePipe,
  Delete,
  Get,
  Headers,
  HttpCode,
  Param,
  ParseIntPipe,
  ParseUUIDPipe,
  Post,
  Query,
  UseGuards,
} from "@nestjs/common";
import {
  ApiBearerAuth,
  ApiCreatedResponse,
  ApiExtraModels,
  ApiHeader,
  ApiOkResponse,
  ApiProperty,
  ApiPropertyOptional,
  ApiQuery,
  ApiTags,
} from "@nestjs/swagger";
import { ArrayMaxSize, ArrayMinSize, IsArray, IsBoolean, IsIn, IsOptional, IsString, IsUUID, MaxLength } from "class-validator";
import { AuthGuard, CurrentIdentity, RegieAccess } from "../auth/auth.guards.ts";
import type { AuthenticatedIdentity } from "../auth/auth.service.ts";
import { MAX_POST_MEDIA, STORY_REACTIONS, type PostKind } from "./posts.ts";
import { PostsService } from "./posts.service.ts";

class CreatePostDto {
  @ApiPropertyOptional({ maxLength: 500, nullable: true })
  @IsOptional()
  @IsString()
  @MaxLength(500)
  body?: string | null;

  @ApiProperty({ type: [String], maxItems: MAX_POST_MEDIA, uniqueItems: true })
  @IsArray()
  @ArrayMaxSize(MAX_POST_MEDIA)
  @IsUUID("4", { each: true })
  mediaIds!: string[];

  @ApiProperty({ enum: ["public", "followers"] })
  @IsIn(["public", "followers"])
  visibility!: "public" | "followers";

  @ApiPropertyOptional({ enum: ["normal", "avatar_update", "cover_update"] })
  @IsOptional()
  @IsIn(["normal", "avatar_update", "cover_update"])
  kind?: PostKind;
}

class CreateStoryDto {
  @ApiProperty({ type: [String], minItems: 1, maxItems: MAX_POST_MEDIA, uniqueItems: true })
  @IsArray()
  @ArrayMinSize(1)
  @ArrayMaxSize(MAX_POST_MEDIA)
  @IsUUID("4", { each: true })
  mediaIds!: string[];

  @ApiProperty({ enum: ["public", "followers"] })
  @IsIn(["public", "followers"])
  visibility!: "public" | "followers";
}

class CreateCommentDto {
  @ApiProperty({ minLength: 1, maxLength: 500 })
  @IsString()
  @MaxLength(500)
  body!: string;

  @ApiPropertyOptional({ format: "uuid", nullable: true })
  @IsOptional()
  @IsUUID()
  parentId?: string | null;
}

class ModerateContentDto {
  @ApiProperty() @IsBoolean() approved!: boolean;
  @ApiPropertyOptional({ maxLength: 500 }) @IsOptional() @IsString() @MaxLength(500) reason?: string;
}

class StoryReactionDto {
  @ApiProperty({
    type: "string",
    description: `Réaction rapide autorisée : ${STORY_REACTIONS.join(", ")}.`,
  })
  @IsIn(STORY_REACTIONS)
  reaction!: (typeof STORY_REACTIONS)[number];
}

class LikeResponse {
  @ApiProperty({ format: "uuid" }) postId!: string;
  @ApiProperty() liked!: boolean;
  @ApiProperty({ type: "integer", minimum: 0 }) likeCount!: number;
}

class NewPostsCountResponse {
  @ApiProperty({ type: "integer", minimum: 0, maximum: 99 }) count!: number;
}

class MediaVariantResponse {
  @ApiProperty({ format: "uuid" }) mediaId!: string;
  @ApiProperty({ enum: ["image", "video"] }) mediaType!: string;
  @ApiProperty({ type: "integer", nullable: true }) width!: number | null;
  @ApiProperty({ type: "integer", nullable: true }) height!: number | null;
  @ApiProperty({ type: "number", nullable: true }) durationSeconds!: number | null;
  @ApiProperty({ type: "object", additionalProperties: { type: "string" } }) variants!: Record<string, string>;
}

class PostResponse {
  @ApiProperty({ format: "uuid" }) id!: string;
  @ApiProperty({ format: "uuid" }) ownerId!: string;
  @ApiProperty() ownerName!: string;
  @ApiProperty({ type: "string", nullable: true }) ownerAvatarUrl!: string | null;
  @ApiProperty() ownerFollowed!: boolean;
  @ApiProperty() ownerVerified!: boolean;
  @ApiProperty() isMine!: boolean;
  @ApiProperty({ type: "string", nullable: true, maxLength: 500 }) body!: string | null;
  @ApiProperty({ enum: ["normal", "avatar_update", "cover_update"] }) kind!: PostKind;
  @ApiProperty({ enum: ["public", "followers"] }) visibility!: string;
  @ApiProperty({ enum: ["pending_moderation", "published", "rejected", "withdrawn"] }) status!: string;
  @ApiProperty({ format: "date-time" }) createdAt!: Date;
  @ApiProperty({ type: [MediaVariantResponse] }) media!: MediaVariantResponse[];
  @ApiProperty({ type: "integer", minimum: 0 }) likeCount!: number;
  @ApiProperty({ type: "integer", minimum: 0 }) commentCount!: number;
  @ApiProperty() liked!: boolean;
  @ApiProperty() saved!: boolean;
}

class CommentResponse {
  @ApiProperty({ format: "uuid" }) id!: string;
  @ApiProperty({ format: "uuid" }) postId!: string;
  @ApiProperty({ format: "uuid" }) userId!: string;
  @ApiProperty() authorName!: string;
  @ApiProperty() isMine!: boolean;
  @ApiProperty({ maxLength: 500 }) body!: string;
  @ApiProperty({ enum: ["pending_moderation", "published", "rejected", "withdrawn"] }) status!: string;
  @ApiProperty({ type: "string", nullable: true }) avatarUrl!: string | null;
  @ApiProperty({ type: "integer", minimum: 0 }) replyCount!: number;
  @ApiProperty({ type: "integer", minimum: 0 }) likeCount!: number;
  @ApiProperty() likedByMe!: boolean;
  @ApiProperty() likedByPostAuthor!: boolean;
  @ApiProperty() pinned!: boolean;
  @ApiProperty({ format: "date-time" }) createdAt!: Date;
}

class StoryResponse {
  @ApiProperty({ format: "uuid" }) id!: string;
  @ApiProperty({ format: "uuid" }) ownerId!: string;
  @ApiProperty() ownerName!: string;
  @ApiProperty({ type: "string", nullable: true }) ownerAvatarUrl!: string | null;
  @ApiProperty() isMine!: boolean;
  @ApiProperty({ enum: ["public", "followers"] }) visibility!: string;
  @ApiProperty({ enum: ["pending_moderation", "published", "rejected", "withdrawn"] }) status!: string;
  @ApiProperty({ format: "date-time" }) createdAt!: Date;
  @ApiProperty({ format: "date-time" }) expiresAt!: Date;
  @ApiProperty({ type: [MediaVariantResponse] }) media!: MediaVariantResponse[];
  @ApiProperty() viewed!: boolean;
}

class ContentPageResponse {
  @ApiProperty({ type: [PostResponse] }) items!: PostResponse[];
  @ApiProperty({ type: "string", nullable: true }) nextCursor!: string | null;
}

class CommentPageResponse {
  @ApiProperty({ type: [CommentResponse] }) items!: CommentResponse[];
  @ApiProperty({ type: "string", nullable: true }) nextCursor!: string | null;
}

class StoryPageResponse {
  @ApiProperty({ type: [StoryResponse] }) items!: StoryResponse[];
  @ApiProperty({ type: "string", nullable: true }) nextCursor!: string | null;
}

class SaveResponse {
  @ApiProperty({ format: "uuid" }) postId!: string;
  @ApiProperty() saved!: boolean;
}

@Controller("posts")
@ApiTags("Publications")
@ApiBearerAuth()
@ApiExtraModels(PostResponse, MediaVariantResponse, ContentPageResponse, CommentResponse, CommentPageResponse)
@UseGuards(AuthGuard)
export class PostsController {
  private readonly posts: PostsService;

  constructor(posts: PostsService) {
    this.posts = posts;
  }

  @Post()
  @ApiHeader({ name: "idempotency-key", required: true })
  @ApiCreatedResponse({ description: "Publication soumise à la modération.", type: PostResponse })
  async create(
    @CurrentIdentity() identity: AuthenticatedIdentity,
    @Headers("idempotency-key") key: string | undefined,
    @Body() body: CreatePostDto,
  ) {
    return this.posts.createPost(identity.userId, key, {
      body: body.body ?? null,
      visibility: body.visibility,
      mediaIds: body.mediaIds ?? [],
      kind: body.kind ?? "normal",
    });
  }

  @Get()
  @ApiOkResponse({ description: "Page de publications visibles par le membre.", type: ContentPageResponse })
  async feed(
    @CurrentIdentity() identity: AuthenticatedIdentity,
    @Query("cursor") cursor: string | undefined,
    @Query("limit", new DefaultValuePipe(20), ParseIntPipe) limit: number,
    @Query("ownerId", new ParseUUIDPipe({ version: "4", optional: true })) ownerId: string | undefined,
  ) {
    return this.posts.feed(identity.userId, cursor, limit, ownerId);
  }

  @Get("nouveautes")
  @ApiOkResponse({ description: "Nombre léger de publications nouvelles visibles par le membre.", type: NewPostsCountResponse })
  async newPostsCount(
    @CurrentIdentity() identity: AuthenticatedIdentity,
    @Query("apres") afterInput: string | undefined,
  ) {
    return this.posts.countNewPosts(identity.userId, afterInput);
  }

  @Get("saved")
  @ApiOkResponse({ description: "Publications enregistrées par le membre.", type: ContentPageResponse })
  async saved(
    @CurrentIdentity() identity: AuthenticatedIdentity,
    @Query("cursor") cursor: string | undefined,
    @Query("limit", new DefaultValuePipe(20), ParseIntPipe) limit: number,
  ) {
    return this.posts.saved(identity.userId, cursor, limit);
  }

  @Get(":id")
  @ApiOkResponse({ type: PostResponse })
  async get(@CurrentIdentity() identity: AuthenticatedIdentity, @Param("id", ParseUUIDPipe) id: string) {
    return this.posts.getPost(identity.userId, id);
  }

  @Delete("comments/:id")
  @HttpCode(200)
  @ApiOkResponse({ description: "Commentaire supprimé par son auteur ou par l’auteur de la publication." })
  async withdrawComment(@CurrentIdentity() identity: AuthenticatedIdentity, @Param("id", ParseUUIDPipe) id: string) {
    return this.posts.withdrawComment(identity.userId, id);
  }

  @Get("comments/:id/replies")
  @ApiOkResponse({ type: CommentPageResponse })
  async commentReplies(
    @CurrentIdentity() identity: AuthenticatedIdentity,
    @Param("id", ParseUUIDPipe) id: string,
    @Query("cursor") cursor: string | undefined,
    @Query("limit", new DefaultValuePipe(20), ParseIntPipe) limit: number,
  ) {
    return this.posts.commentReplies(identity.userId, id, cursor, limit);
  }

  @Post("comments/:id/like")
  @HttpCode(200)
  async likeComment(@CurrentIdentity() identity: AuthenticatedIdentity, @Param("id", ParseUUIDPipe) id: string) {
    return this.posts.likeComment(identity.userId, id, true);
  }

  @Delete("comments/:id/like")
  @HttpCode(200)
  async unlikeComment(@CurrentIdentity() identity: AuthenticatedIdentity, @Param("id", ParseUUIDPipe) id: string) {
    return this.posts.likeComment(identity.userId, id, false);
  }

  @Post("comments/:id/pin")
  @HttpCode(200)
  async pinComment(@CurrentIdentity() identity: AuthenticatedIdentity, @Param("id", ParseUUIDPipe) id: string) {
    return this.posts.pinComment(identity.userId, id, true);
  }

  @Delete("comments/:id/pin")
  @HttpCode(200)
  async unpinComment(@CurrentIdentity() identity: AuthenticatedIdentity, @Param("id", ParseUUIDPipe) id: string) {
    return this.posts.pinComment(identity.userId, id, false);
  }

  @Delete(":id")
  @HttpCode(200)
  @ApiOkResponse({ description: "Publication masquée par son auteur." })
  async withdraw(@CurrentIdentity() identity: AuthenticatedIdentity, @Param("id", ParseUUIDPipe) id: string) {
    return this.posts.withdrawPost(identity.userId, id);
  }

  @Post(":id/like")
  @HttpCode(200)
  @ApiOkResponse({ type: LikeResponse })
  async like(@CurrentIdentity() identity: AuthenticatedIdentity, @Param("id", ParseUUIDPipe) id: string) {
    return this.posts.like(identity.userId, id, true);
  }

  @Delete(":id/like")
  @HttpCode(200)
  @ApiOkResponse({ type: LikeResponse })
  async unlike(@CurrentIdentity() identity: AuthenticatedIdentity, @Param("id", ParseUUIDPipe) id: string) {
    return this.posts.like(identity.userId, id, false);
  }

  @Post(":id/save")
  @HttpCode(200)
  @ApiOkResponse({ type: SaveResponse })
  async save(@CurrentIdentity() identity: AuthenticatedIdentity, @Param("id", ParseUUIDPipe) id: string) {
    return this.posts.save(identity.userId, id, true);
  }

  @Delete(":id/save")
  @HttpCode(200)
  @ApiOkResponse({ type: SaveResponse })
  async unsave(@CurrentIdentity() identity: AuthenticatedIdentity, @Param("id", ParseUUIDPipe) id: string) {
    return this.posts.save(identity.userId, id, false);
  }

  @Get(":id/comments")
  @ApiOkResponse({ description: "Commentaires publiés et commentaires en attente visibles par leur auteur.", type: CommentPageResponse })
  async comments(
    @CurrentIdentity() identity: AuthenticatedIdentity,
    @Param("id", ParseUUIDPipe) id: string,
    @Query("cursor") cursor: string | undefined,
    @Query("limit", new DefaultValuePipe(20), ParseIntPipe) limit: number,
  ) {
    return this.posts.comments(identity.userId, id, cursor, limit);
  }

  @Post(":id/comments")
  @ApiHeader({ name: "idempotency-key", required: true })
  @ApiCreatedResponse({ description: "Commentaire publié immédiatement ou envoyé en modération par le filtre automatique.", type: CommentResponse })
  async addComment(
    @CurrentIdentity() identity: AuthenticatedIdentity,
    @Param("id", ParseUUIDPipe) id: string,
    @Headers("idempotency-key") key: string | undefined,
    @Body() body: CreateCommentDto,
  ) {
    return this.posts.createComment(identity.userId, id, key, body.body, body.parentId ?? null);
  }
}

@Controller("stories")
@ApiTags("Stories")
@ApiBearerAuth()
@ApiExtraModels(StoryResponse, MediaVariantResponse, StoryPageResponse)
@UseGuards(AuthGuard)
export class StoriesController {
  private readonly posts: PostsService;

  constructor(posts: PostsService) {
    this.posts = posts;
  }

  @Post()
  @ApiHeader({ name: "idempotency-key", required: true })
  @ApiCreatedResponse({ description: "Story soumise à la modération et expirant après 24 h.", type: StoryResponse })
  async create(
    @CurrentIdentity() identity: AuthenticatedIdentity,
    @Headers("idempotency-key") key: string | undefined,
    @Body() body: CreateStoryDto,
  ) {
    return this.posts.createStory(identity.userId, key, body.visibility, body.mediaIds);
  }

  @Get()
  @ApiOkResponse({ description: "Stories actives visibles par le membre.", type: StoryPageResponse })
  @ApiQuery({ name: "followingOnly", required: false, type: Boolean })
  async list(
    @CurrentIdentity() identity: AuthenticatedIdentity,
    @Query("cursor") cursor: string | undefined,
    @Query("limit", new DefaultValuePipe(20), ParseIntPipe) limit: number,
    @Query("followingOnly") followingOnlyInput: string | undefined,
  ) {
    if (followingOnlyInput !== undefined && followingOnlyInput !== "true" && followingOnlyInput !== "false") {
      throw new BadRequestException("Le filtre des stories suivies est invalide.");
    }
    return this.posts.stories(
      identity.userId,
      cursor,
      limit,
      followingOnlyInput === "true",
    );
  }

  @Get(":id")
  @ApiOkResponse({ description: "Story active, avec l’état de lecture du membre.", type: StoryResponse })
  async get(@CurrentIdentity() identity: AuthenticatedIdentity, @Param("id", ParseUUIDPipe) id: string) {
    return this.posts.story(identity.userId, id);
  }

  @Post(":id/view")
  @HttpCode(200)
  @ApiOkResponse({ description: "Marque la story comme vue de manière idempotente." })
  async view(@CurrentIdentity() identity: AuthenticatedIdentity, @Param("id", ParseUUIDPipe) id: string) {
    return this.posts.viewStory(identity.userId, id);
  }

  @Post(":id/reactions")
  @HttpCode(200)
  @ApiOkResponse({ description: "Enregistre une réaction rapide, sans message libre." })
  async react(
    @CurrentIdentity() identity: AuthenticatedIdentity,
    @Param("id", ParseUUIDPipe) id: string,
    @Body() body: StoryReactionDto,
  ) {
    return this.posts.reactToStory(identity.userId, id, body.reaction);
  }

  @Delete(":id")
  @HttpCode(200)
  @ApiOkResponse({ description: "Story masquée par son auteur." })
  async withdraw(@CurrentIdentity() identity: AuthenticatedIdentity, @Param("id", ParseUUIDPipe) id: string) {
    return this.posts.withdrawStory(identity.userId, id);
  }

}

@Controller("posts/moderation")
@ApiTags("Modération des publications")
@ApiBearerAuth()
export class PostsModerationController {
  private readonly posts: PostsService;

  constructor(posts: PostsService) {
    this.posts = posts;
  }

  @Get(":kind")
  @RegieAccess()
  @ApiOkResponse({ description: "Page de contenus en attente de modération." })
  async queue(
    @Param("kind") kindInput: string,
    @Query("cursor") cursor: string | undefined,
    @Query("limit", new DefaultValuePipe(20), ParseIntPipe) limit: number,
  ) {
    return this.posts.moderationPage(requireContentKind(kindInput), cursor, limit);
  }

  @Post(":kind/:id")
  @HttpCode(200)
  @RegieAccess()
  @ApiOkResponse({ description: "Décision de modération." })
  async moderate(
    @Param("kind") kindInput: string,
    @Param("id", ParseUUIDPipe) id: string,
    @CurrentIdentity() identity: AuthenticatedIdentity,
    @Body() body: ModerateContentDto,
  ) {
    return this.posts.moderate(requireContentKind(kindInput), id, body.approved, body.reason, identity.userId);
  }
}

function requireContentKind(value: string): "posts" | "stories" | "comments" {
  if (value === "posts" || value === "stories" || value === "comments") return value;
  throw new BadRequestException("Type de contenu à modérer inconnu.");
}

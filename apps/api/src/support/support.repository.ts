import { BadRequestException, Inject, Injectable, NotFoundException } from "@nestjs/common";
import { randomUUID } from "node:crypto";
import type { Pool } from "pg";
import { DB_POOL } from "../db/database.ts";

@Injectable()
export class SupportRepository {
  private readonly pool: Pool;

  constructor(@Inject(DB_POOL) pool: Pool) {
    this.pool = pool;
  }

  async create(userId: string, subject: string, body: string, attachmentMediaId?: string) {
    const conversationId = randomUUID();
    const messageId = randomUUID();
    const client = await this.pool.connect();
    try {
      await client.query("begin");
      if (attachmentMediaId) {
        const media = await client.query(
          `select 1 from media_assets where id = $1 and owner_id = $2 and status = 'ready'`,
          [attachmentMediaId, userId],
        );
        if (!media.rowCount) throw new BadRequestException("Cette capture ne peut pas être jointe.");
      }
      await client.query(
        `insert into support_conversations (id, user_id, subject) values ($1, $2, $3)`,
        [conversationId, userId, subject],
      );
      await client.query(
        `insert into support_messages (id, conversation_id, author_id, body, attachment_media_id)
         values ($1, $2, $3, $4, $5)`,
        [messageId, conversationId, userId, body, attachmentMediaId ?? null],
      );
      await client.query("commit");
      return { conversationId, messageId };
    } catch (error) {
      await client.query("rollback");
      throw error;
    } finally {
      client.release();
    }
  }

  async messagesForUser(userId: string) {
    const result = await this.pool.query<SupportMessageRow>(
      `select c.id as conversation_id, c.subject, c.status, m.id, m.author_id,
              m.body, m.attachment_media_id, m.staff_reply, m.created_at
       from support_conversations c
       join support_messages m on m.conversation_id = c.id
       where c.user_id = $1
       order by c.updated_at desc, m.created_at, m.id`,
      [userId],
    );
    return result.rows.map(mapSupportMessage);
  }

  async inbox() {
    const result = await this.pool.query<SupportMessageRow>(
      `select c.id as conversation_id, c.subject, c.status, m.id, m.author_id,
              m.body, m.attachment_media_id, m.staff_reply, m.created_at
       from support_conversations c
       join support_messages m on m.conversation_id = c.id
       order by c.updated_at desc, m.created_at, m.id
       limit 500`,
    );
    return result.rows.map(mapSupportMessage);
  }

  async reply(staffId: string, messageId: string, body: string) {
    const client = await this.pool.connect();
    try {
      await client.query("begin");
      const conversation = await client.query<{ id: string; user_id: string }>(
        `select c.id, c.user_id from support_conversations c
         join support_messages m on m.conversation_id = c.id
         where m.id = $1 for update of c`,
        [messageId],
      );
      const row = conversation.rows[0];
      if (!row) throw new NotFoundException("Cette demande d’aide est introuvable.");
      const replyId = randomUUID();
      await client.query(
        `insert into support_messages (id, conversation_id, author_id, body, staff_reply)
         values ($1, $2, $3, $4, true)`,
        [replyId, row.id, staffId, body],
      );
      await client.query(
        `update support_conversations set status = 'answered', updated_at = now() where id = $1`,
        [row.id],
      );
      await client.query("commit");
      return { conversationId: row.id, recipientId: row.user_id, messageId: replyId };
    } catch (error) {
      await client.query("rollback");
      throw error;
    } finally {
      client.release();
    }
  }
}

interface SupportMessageRow {
  conversation_id: string;
  subject: string;
  status: string;
  id: string;
  author_id: string;
  body: string;
  attachment_media_id: string | null;
  staff_reply: boolean;
  created_at: Date;
}

function mapSupportMessage(row: SupportMessageRow) {
  return {
    conversationId: row.conversation_id,
    subject: row.subject,
    status: row.status,
    id: row.id,
    authorId: row.author_id,
    body: row.body,
    attachmentMediaId: row.attachment_media_id,
    staffReply: row.staff_reply,
    createdAt: row.created_at,
  };
}

import { Migration } from "@medusajs/framework/mikro-orm/migrations";

export class Migration20260528172712 extends Migration {

  override async up(): Promise<void> {
    this.addSql(`create table if not exists "subscription" ("id" text not null, "customer_id" text not null, "variant_id" text not null, "cadence" text check ("cadence" in ('weekly', 'fortnightly', 'monthly')) not null default 'monthly', "status" text check ("status" in ('active', 'paused', 'cancelled')) not null default 'active', "quantity" integer not null default 1, "next_delivery_date" timestamptz not null, "last_swapped_at" timestamptz null, "created_at" timestamptz not null default now(), "updated_at" timestamptz not null default now(), "deleted_at" timestamptz null, constraint "subscription_pkey" primary key ("id"));`);
    this.addSql(`CREATE INDEX IF NOT EXISTS "IDX_subscription_deleted_at" ON "subscription" ("deleted_at") WHERE deleted_at IS NULL;`);
  }

  override async down(): Promise<void> {
    this.addSql(`drop table if exists "subscription" cascade;`);
  }

}

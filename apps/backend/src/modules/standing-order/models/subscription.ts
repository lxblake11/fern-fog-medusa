import { model } from "@medusajs/framework/utils";

export const Subscription = model.define("subscription", {
  id: model.id().primaryKey(),
  customer_id: model.text(),
  variant_id: model.text(),
  cadence: model.enum(["weekly", "fortnightly", "monthly"]).default("monthly"),
  status: model
    .enum(["active", "paused", "cancelled"])
    .default("active"),
  quantity: model.number().default(1),
  next_delivery_date: model.dateTime(),
  last_swapped_at: model.dateTime().nullable(),
});

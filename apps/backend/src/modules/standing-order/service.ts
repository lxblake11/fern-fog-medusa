import { MedusaService } from "@medusajs/framework/utils";
import { Subscription } from "./models/subscription";

const CADENCE_DAYS: Record<string, number> = {
  weekly: 7,
  fortnightly: 14,
  monthly: 30,
};

function addDays(from: Date, days: number): Date {
  const d = new Date(from);
  d.setDate(d.getDate() + days);
  return d;
}

class StandingOrderModuleService extends MedusaService({
  Subscription,
}) {
  // Compute the next delivery date from a cadence, starting at `from`.
  computeNextDelivery(cadence: string, from: Date = new Date()): Date {
    const days = CADENCE_DAYS[cadence] ?? CADENCE_DAYS.monthly;
    return addDays(from, days);
  }

  async pause(id: string) {
    return await this.updateSubscriptions({ id, status: "paused" });
  }

  async resume(id: string) {
    const [sub] = await this.listSubscriptions({ id });
    if (!sub) {
      throw new Error(`Subscription ${id} not found`);
    }
    return await this.updateSubscriptions({
      id,
      status: "active",
      next_delivery_date: this.computeNextDelivery(sub.cadence),
    });
  }

  async cancel(id: string) {
    return await this.updateSubscriptions({ id, status: "cancelled" });
  }

  // Skip the next delivery: push next_delivery_date forward by one cadence cycle.
  async skipNext(id: string) {
    const [sub] = await this.listSubscriptions({ id });
    if (!sub) {
      throw new Error(`Subscription ${id} not found`);
    }
    const base = sub.next_delivery_date
      ? new Date(sub.next_delivery_date)
      : new Date();
    return await this.updateSubscriptions({
      id,
      next_delivery_date: this.computeNextDelivery(sub.cadence, base),
    });
  }

  // Swap the coffee on a subscription to a different variant.
  async swapVariant(id: string, variant_id: string) {
    return await this.updateSubscriptions({
      id,
      variant_id,
      last_swapped_at: new Date(),
    });
  }

  // Advance a fulfilled subscription to its next cycle.
  async advanceCadence(id: string) {
    const [sub] = await this.listSubscriptions({ id });
    if (!sub) {
      throw new Error(`Subscription ${id} not found`);
    }
    return await this.updateSubscriptions({
      id,
      next_delivery_date: this.computeNextDelivery(sub.cadence),
    });
  }
}

export default StandingOrderModuleService;

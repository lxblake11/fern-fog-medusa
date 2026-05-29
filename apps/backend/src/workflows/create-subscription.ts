import {
  createStep,
  createWorkflow,
  StepResponse,
  WorkflowResponse,
} from "@medusajs/framework/workflows-sdk";
import { STANDING_ORDER_MODULE } from "../modules/standing-order";
import StandingOrderModuleService from "../modules/standing-order/service";

export type CreateSubscriptionInput = {
  customer_id: string;
  variant_id: string;
  cadence?: "weekly" | "fortnightly" | "monthly";
  quantity?: number;
};

const createSubscriptionStep = createStep(
  "create-subscription-step",
  async (input: CreateSubscriptionInput, { container }) => {
    const service: StandingOrderModuleService = container.resolve(
      STANDING_ORDER_MODULE
    );

    const cadence = input.cadence ?? "monthly";

    const subscription = await service.createSubscriptions({
      customer_id: input.customer_id,
      variant_id: input.variant_id,
      cadence,
      quantity: input.quantity ?? 1,
      next_delivery_date: service.computeNextDelivery(cadence),
    });

    return new StepResponse(subscription, subscription.id);
  },
  // Compensation: if a later step fails, undo the create.
  async (subscriptionId: string | undefined, { container }) => {
    if (!subscriptionId) {
      return;
    }
    const service: StandingOrderModuleService = container.resolve(
      STANDING_ORDER_MODULE
    );
    await service.deleteSubscriptions(subscriptionId);
  }
);

export const createSubscriptionWorkflow = createWorkflow(
  "create-subscription",
  (input: CreateSubscriptionInput) => {
    const subscription = createSubscriptionStep(input);
    return new WorkflowResponse(subscription);
  }
);

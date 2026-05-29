import { MedusaRequest, MedusaResponse } from "@medusajs/framework/http";
import { STANDING_ORDER_MODULE } from "../../../modules/standing-order";
import StandingOrderModuleService from "../../../modules/standing-order/service";
import { createSubscriptionWorkflow } from "../../../workflows/create-subscription";

// POST /store/subscriptions — create a standing order.
// NOTE: public for demo. customer_id is explicit in the contract; to gate this
// to an authenticated customer, read customer_id from req.auth_context instead
// of the body — the module and data model are unaffected.
export async function POST(req: MedusaRequest, res: MedusaResponse) {
  const body = req.body as {
    customer_id?: string;
    variant_id?: string;
    cadence?: "weekly" | "fortnightly" | "monthly";
    quantity?: number;
  };

  if (!body?.customer_id || !body?.variant_id) {
    return res.status(400).json({
      message: "customer_id and variant_id are required",
    });
  }

  const { result } = await createSubscriptionWorkflow(req.scope).run({
    input: {
      customer_id: body.customer_id,
      variant_id: body.variant_id,
      cadence: body.cadence,
      quantity: body.quantity,
    },
  });

  return res.status(201).json({ subscription: result });
}

// GET /store/subscriptions?customer_id=... — list a customer's subscriptions.
export async function GET(req: MedusaRequest, res: MedusaResponse) {
  const service: StandingOrderModuleService = req.scope.resolve(
    STANDING_ORDER_MODULE
  );

  const customerId = req.query.customer_id as string | undefined;
  const filters = customerId ? { customer_id: customerId } : {};

  const subscriptions = await service.listSubscriptions(filters);
  return res.json({ subscriptions });
}

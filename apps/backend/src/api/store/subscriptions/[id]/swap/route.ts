import { MedusaRequest, MedusaResponse } from "@medusajs/framework/http";
import { STANDING_ORDER_MODULE } from "../../../../../modules/standing-order";
import StandingOrderModuleService from "../../../../../modules/standing-order/service";

export async function POST(req: MedusaRequest, res: MedusaResponse) {
  const service: StandingOrderModuleService = req.scope.resolve(
    STANDING_ORDER_MODULE
  );
  const { id } = req.params;
  const body = req.body as { variant_id?: string };

  if (!body?.variant_id) {
    return res.status(400).json({ message: "variant_id is required" });
  }

  const subscription = await service.swapVariant(id, body.variant_id);
  return res.json({ subscription });
}

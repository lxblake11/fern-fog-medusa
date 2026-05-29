import { MedusaRequest, MedusaResponse } from "@medusajs/framework/http";
import { STANDING_ORDER_MODULE } from "../../../../../modules/standing-order";
import StandingOrderModuleService from "../../../../../modules/standing-order/service";

export async function POST(req: MedusaRequest, res: MedusaResponse) {
  const service: StandingOrderModuleService = req.scope.resolve(
    STANDING_ORDER_MODULE
  );
  const { id } = req.params;
  const subscription = await service.skipNext(id);
  return res.json({ subscription });
}

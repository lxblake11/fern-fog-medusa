import StandingOrderModuleService from "./service";
import { Module } from "@medusajs/framework/utils";

export const STANDING_ORDER_MODULE = "standingOrder";

export default Module(STANDING_ORDER_MODULE, {
  service: StandingOrderModuleService,
});

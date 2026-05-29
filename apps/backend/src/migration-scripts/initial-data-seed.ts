import { MedusaContainer } from "@medusajs/framework";
import {
  ContainerRegistrationKeys,
  ModuleRegistrationName,
  Modules,
  ProductStatus,
} from "@medusajs/framework/utils";
import {
  createApiKeysWorkflow,
  createInventoryLevelsWorkflow,
  createProductCategoriesWorkflow,
  createProductsWorkflow,
  createRegionsWorkflow,
  createSalesChannelsWorkflow,
  createShippingOptionsWorkflow,
  createStockLocationsWorkflow,
  createStoresWorkflow,
  createTaxRegionsWorkflow,
  linkSalesChannelsToApiKeyWorkflow,
  linkSalesChannelsToStockLocationWorkflow,
} from "@medusajs/medusa/core-flows";

type Coffee = {
  title: string;
  handle: string;
  category: "Single Origin" | "Blends";
  description: string;
  base: number;
  kgAdd: number;
  image: string;
};

const GRINDS = ["Whole bean", "Filter", "Espresso", "French press"];
const SIZES: { label: string; add: number }[] = [
  { label: "250g", add: 0 },
  { label: "1kg", add: 0 },
];

const coffees: Coffee[] = [
  {
    title: "Yirgacheffe",
    handle: "yirgacheffe",
    image: `${process.env.MEDUSA_BACKEND_URL ?? "http://localhost:9000"}/static/coffeebag-1-1.png`,
    category: "Single Origin",
    description:
      "From the Gedeo zone of southern Ethiopia, where coffee grows in the shade of the forest it came from. Jasmine, bergamot, stone fruit. Tea-like and bright.",
    base: 21,
    kgAdd: 38,
  },
  {
    title: "Huila",
    handle: "huila",
    image: `${process.env.MEDUSA_BACKEND_URL ?? "http://localhost:9000"}/static/coffeebag-1-2.png`,
    category: "Single Origin",
    description:
      "Grown in the mountains of southern Colombia by smallholders who have farmed these slopes for generations. Red apple, caramel, cocoa. Round and balanced.",
    base: 20,
    kgAdd: 36,
  },
  {
    title: "Old Growth",
    handle: "old-growth",
    image: `${process.env.MEDUSA_BACKEND_URL ?? "http://localhost:9000"}/static/coffeebag-1-3.png`,
    category: "Blends",
    description:
      "Our house blend and the reason a lot of people first find us. Dark chocolate, molasses, toasted walnut. Built for milk, built for mornings.",
    base: 19,
    kgAdd: 34,
  },
  {
    title: "Antigua",
    handle: "antigua",
    image: `${process.env.MEDUSA_BACKEND_URL ?? "http://localhost:9000"}/static/coffeebag-1-4.png`,
    category: "Single Origin",
    description:
      "From the volcanic soils of the Antigua valley in Guatemala. Cocoa nib, brown sugar, orange. Full-bodied and chocolatey with a brightness that keeps it from ever feeling heavy.",
    base: 22,
    kgAdd: 40,
  },
  {
    title: "Marine Layer",
    handle: "marine-layer",
    image: `${process.env.MEDUSA_BACKEND_URL ?? "http://localhost:9000"}/static/coffeebag-1-5.png`,
    category: "Blends",
    description:
      "Our everyday blend, named for the fog that rolls in most mornings. Toffee, almond, soft citrus. Sweet, even, and endlessly drinkable however you brew it.",
    base: 19,
    kgAdd: 36,
  },
  {
    title: "Sidama",
    handle: "sidama",
    image: `${process.env.MEDUSA_BACKEND_URL ?? "http://localhost:9000"}/static/coffeebag-1-6.png`,
    category: "Single Origin",
    description:
      "A natural-process lot from the Sidama region of Ethiopia, dried on raised beds with the fruit still on. Blueberry, cocoa, sweet wine. Wild and berry-forward.",
    base: 23,
    kgAdd: 42,
  },
];

function buildVariants(c: Coffee) {
  return SIZES.flatMap((size) =>
    GRINDS.map((grind) => {
      const usd = size.label === "1kg" ? c.kgAdd : c.base;
      return {
        title: `${size.label} / ${grind}`,
        sku: `${c.handle.toUpperCase()}-${size.label}-${grind
          .toUpperCase()
          .replace(/\s+/g, "")}`,
        options: { Size: size.label, Grind: grind },
        prices: [{ amount: usd, currency_code: "usd" }],
      };
    })
  );
}

export default async function initial_data_seed({
  container,
}: {
  container: MedusaContainer;
}) {
  const logger = container.resolve(ContainerRegistrationKeys.LOGGER);
  const link = container.resolve(ContainerRegistrationKeys.LINK);
  const query = container.resolve(ContainerRegistrationKeys.QUERY);
  const fulfillmentModuleService = container.resolve(
    ModuleRegistrationName.FULFILLMENT
  );

  const countries = ["us"];

  logger.info("Seeding store data...");
  const {
    result: [defaultSalesChannel],
  } = await createSalesChannelsWorkflow(container).run({
    input: {
      salesChannelsData: [
        { name: "Default Sales Channel", description: "Created by Medusa" },
      ],
    },
  });

  const {
    result: [publishableApiKey],
  } = await createApiKeysWorkflow(container).run({
    input: {
      api_keys: [
        {
          title: "Default Publishable API Key",
          type: "publishable",
          created_by: "",
        },
      ],
    },
  });

  await linkSalesChannelsToApiKeyWorkflow(container).run({
    input: { id: publishableApiKey.id, add: [defaultSalesChannel.id] },
  });

  await createStoresWorkflow(container).run({
    input: {
      stores: [
        {
          name: "Fern & Fog Coffee Roasters",
          supported_currencies: [{ currency_code: "usd", is_default: true }],
          default_sales_channel_id: defaultSalesChannel.id,
        },
      ],
    },
  });

  logger.info("Seeding region data...");
  const { result: regionResult } = await createRegionsWorkflow(container).run({
    input: {
      regions: [
        {
          name: "United States",
          currency_code: "usd",
          countries,
          payment_providers: ["pp_system_default"],
        },
      ],
    },
  });
  const region = regionResult[0];

  logger.info("Seeding tax regions...");
  await createTaxRegionsWorkflow(container).run({
    input: countries.map((country_code) => ({
      country_code,
      provider_id: "tp_system",
    })),
  });

  logger.info("Seeding stock location data...");
  const { result: stockLocationResult } = await createStockLocationsWorkflow(
    container
  ).run({
    input: {
      locations: [
        {
          name: "Southeast Portland Roastery",
          address: { city: "Portland", country_code: "US", address_1: "" },
        },
      ],
    },
  });
  const stockLocation = stockLocationResult[0];

  await link.create({
    [Modules.STOCK_LOCATION]: { stock_location_id: stockLocation.id },
    [Modules.FULFILLMENT]: { fulfillment_provider_id: "manual_manual" },
  });

  logger.info("Seeding fulfillment data...");
  const { data: shippingProfileResult } = await query.graph({
    entity: "shipping_profile",
    fields: ["id"],
  });
  const shippingProfile = shippingProfileResult[0];

  const fulfillmentSet = await fulfillmentModuleService.createFulfillmentSets({
    name: "US delivery",
    type: "shipping",
    service_zones: [
      {
        name: "United States",
        geo_zones: [{ country_code: "us", type: "country" }],
      },
    ],
  });

  await link.create({
    [Modules.STOCK_LOCATION]: { stock_location_id: stockLocation.id },
    [Modules.FULFILLMENT]: { fulfillment_set_id: fulfillmentSet.id },
  });

  await createShippingOptionsWorkflow(container).run({
    input: [
      {
        name: "Standard Shipping",
        price_type: "flat",
        provider_id: "manual_manual",
        service_zone_id: fulfillmentSet.service_zones[0].id,
        shipping_profile_id: shippingProfile.id,
        type: {
          label: "Standard",
          description: "Ships within 24 hours.",
          code: "standard",
        },
        prices: [
          { currency_code: "usd", amount: 6 },
          { region_id: region.id, amount: 6 },
        ],
        rules: [
          { attribute: "enabled_in_store", value: "true", operator: "eq" },
          { attribute: "is_return", value: "false", operator: "eq" },
        ],
      },
    ],
  });
  logger.info("Finished seeding fulfillment data.");

  await linkSalesChannelsToStockLocationWorkflow(container).run({
    input: { id: stockLocation.id, add: [defaultSalesChannel.id] },
  });

  logger.info("Seeding product data...");
  const { result: categoryResult } = await createProductCategoriesWorkflow(
    container
  ).run({
    input: {
      product_categories: [
        { name: "Single Origin", is_active: true },
        { name: "Blends", is_active: true },
      ],
    },
  });

  await createProductsWorkflow(container).run({
    input: {
      products: coffees.map((c) => ({
        title: c.title,
        handle: c.handle,
        description: c.description,
        thumbnail: c.image,
        images: [{ url: c.image }],
        category_ids: [
          categoryResult.find((cat) => cat.name === c.category)!.id,
        ],
        weight: 250,
        status: ProductStatus.PUBLISHED,
        shipping_profile_id: shippingProfile.id,
        options: [
          { title: "Size", values: SIZES.map((s) => s.label) },
          { title: "Grind", values: GRINDS },
        ],
        variants: buildVariants(c),
        sales_channels: [{ id: defaultSalesChannel.id }],
      })),
    },
  });
  logger.info("Finished seeding product data.");

  logger.info("Seeding inventory levels.");
  const { data: inventoryItems } = await query.graph({
    entity: "inventory_item",
    fields: ["id"],
  });

  await createInventoryLevelsWorkflow(container).run({
    input: {
      inventory_levels: inventoryItems.map((item) => ({
        location_id: stockLocation.id,
        stocked_quantity: 1000000,
        inventory_item_id: item.id,
      })),
    },
  });
  logger.info("Finished seeding inventory levels data.");
}

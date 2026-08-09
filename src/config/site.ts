import { env } from "@/config/env";

export const siteConfig = {
  name: "NEXORA",
  nameLower: "nexora",
  tagline: "A smarter way to discover, compare, and buy products online.",
  description:
    "NEXORA is a premium multi-vendor e-commerce marketplace where customers can discover, compare, purchase, and track products from trusted sellers.",
  url: env.NEXT_PUBLIC_APP_URL,
  currency: env.NEXT_PUBLIC_CURRENCY,
  currencyLocale: env.NEXT_PUBLIC_CURRENCY_LOCALE,
  locale: "en",
  defaultLanguage: "en",
  storefrontDefault: env.NEXT_PUBLIC_DEFAULT_STOREFRONT,
  shipping: {
    freeShippingThreshold: 50000,
    defaultService: "standard",
  },
  support: {
    email: "support@nexora.example",
    phone: "",
  },
  company: {
    name: "NEXORA Marketplace",
    legal: "NEXORA Technologies",
    addressLine: "123 Innovation Avenue",
    city: "Douala",
    country: "Cameroon",
  },
  nav: {
    main: [
      { href: "/shop", label: "Shop" },
      { href: "/shop/categories", label: "Categories" },
      { href: "/brands", label: "Brands" },
      { href: "/deals", label: "Deals" },
      { href: "/sellers", label: "Sellers" },
    ],
    account: [
      { href: "/account", label: "Dashboard" },
      { href: "/account/orders", label: "Orders" },
      { href: "/account/wishlist", label: "Wishlist" },
      { href: "/account/reviews", label: "Reviews" },
      { href: "/account/addresses", label: "Addresses" },
      { href: "/account/settings", label: "Settings" },
    ],
  },
} as const;

export type SiteConfig = typeof siteConfig;

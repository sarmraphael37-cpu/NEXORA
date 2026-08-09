import Link from "next/link";
import { ArrowRight, BadgeCheck, BrainCircuit, ShieldCheck, Sparkles } from "lucide-react";
import { Button } from "@/components/ui/button";
import { Card, CardContent } from "@/components/ui/card";
import { Badge } from "@/components/ui/badge";

export default function Home() {
  return (
    <div className="flex flex-col">
      <Hero />
      <TrustBar />
      <ValueProps />
      <Experiences />
      <CtaBand />
    </div>
  );
}

function Hero() {
  return (
    <section className="relative overflow-hidden border-b border-border">
      <div className="container-px flex flex-col items-center gap-8 py-24 text-center sm:py-32">
        <Badge variant="secondary" className="h-6 gap-1.5 rounded-full">
          <Sparkles aria-hidden="true" className="size-3.5 text-primary" />
          AI-powered marketplace
        </Badge>
        <div className="max-w-3xl space-y-5">
          <h1 className="font-heading text-4xl font-semibold leading-[1.08] tracking-tight sm:text-6xl">
            Discover smarter.
            <br />
            <span className="text-primary">Buy with confidence.</span>
          </h1>
          <p className="mx-auto max-w-xl text-base leading-relaxed text-muted-foreground sm:text-lg">
            NEXORA is a premium multi-vendor marketplace where intelligent
            search, honest recommendations, and trusted sellers come together
            for a better way to shop online.
          </p>
        </div>
        <div className="flex flex-col gap-3 sm:flex-row">
          <Button render={<Link href="/shop" />} size="lg" className="h-11 px-7">
            Explore the marketplace
            <ArrowRight aria-hidden="true" />
          </Button>
          <Button render={<Link href="/seller" />} variant="outline" size="lg" className="h-11 px-7">
            Become a seller
          </Button>
        </div>
        <p className="text-xs text-muted-foreground">
          Trusted by thousands of shoppers across the region.
        </p>
      </div>
    </section>
  );
}

function TrustBar() {
  const items = [
    "Verified sellers",
    "Secure payments",
    "Order tracking",
    "Easy returns",
  ];
  return (
    <div className="border-b border-border bg-muted/40">
      <div className="container-px flex flex-wrap items-center justify-center gap-x-10 gap-y-3 py-4 text-sm text-muted-foreground">
        {items.map((item) => (
          <span key={item} className="inline-flex items-center gap-2">
            <BadgeCheck aria-hidden="true" className="size-4 text-primary" />
            {item}
          </span>
        ))}
      </div>
    </div>
  );
}

const valueProps = [
  {
    icon: BrainCircuit,
    title: "AI product discovery",
    description:
      "Describe what you need in plain language and our assistant surfaces the products that genuinely match.",
  },
  {
    icon: Sparkles,
    title: "Honest recommendations",
    description:
      "Recommendations are grounded in real catalog data — never invented specs, prices, or reviews.",
  },
  {
    icon: ShieldCheck,
    title: "Trusted marketplace",
    description:
      "Every seller is verified, payments are secure, and your purchase is protected from order to delivery.",
  },
  {
    icon: ArrowRight,
    title: "End-to-end tracking",
    description:
      "Follow your order through every stage — from payment confirmation to out-for-delivery and beyond.",
  },
];

function ValueProps() {
  return (
    <section className="container-px py-20">
      <div className="mb-12 max-w-2xl space-y-3">
        <p className="text-xs font-semibold uppercase tracking-widest text-primary">
          Why NEXORA
        </p>
        <h2 className="font-heading text-3xl font-semibold tracking-tight">
          A marketplace built around the shopper
        </h2>
      </div>
      <div className="grid gap-6 sm:grid-cols-2 lg:grid-cols-4">
        {valueProps.map(({ icon: Icon, title, description }) => (
          <Card key={title} className="border-border">
            <CardContent className="space-y-4 p-6">
              <div className="grid size-11 place-items-center rounded-lg bg-primary/10 text-primary">
                <Icon aria-hidden="true" className="size-5" />
              </div>
              <div className="space-y-1.5">
                <h3 className="text-base font-semibold">{title}</h3>
                <p className="text-sm leading-relaxed text-muted-foreground">
                  {description}
                </p>
              </div>
            </CardContent>
          </Card>
        ))}
      </div>
    </section>
  );
}

function Experiences() {
  return (
    <section className="border-y border-border bg-muted/40">
      <div className="container-px grid gap-10 py-20 md:grid-cols-3">
        <ExperienceCard
          title="Shop the marketplace"
          description="Browse a curated catalog, compare products, and check out in minutes with smart, secure tools."
          cta={{ href: "/shop", label: "Start shopping" }}
        />
        <ExperienceCard
          title="Operate your store"
          description="List products, manage inventory and orders, and grow your business with seller analytics and payouts."
          cta={{ href: "/seller", label: "Open a store" }}
        />
        <ExperienceCard
          title="Run the platform"
          description="Approved sellers, moderated products, and enterprise dashboards keep the marketplace safe and healthy."
          cta={{ href: "/admin", label: "Admin center" }}
        />
      </div>
    </section>
  );
}

function ExperienceCard({
  title,
  description,
  cta,
}: {
  title: string;
  description: string;
  cta: { href: string; label: string };
}) {
  return (
    <div className="space-y-3">
      <h3 className="font-heading text-xl font-semibold">{title}</h3>
      <p className="text-sm leading-relaxed text-muted-foreground">
        {description}
      </p>
      <Button render={<Link href={cta.href} />} variant="link" className="h-auto p-0 text-primary">
        {cta.label}
        <ArrowRight aria-hidden="true" className="size-4" />
      </Button>
    </div>
  );
}

function CtaBand() {
  return (
    <section className="container-px py-20">
      <div className="flex flex-col items-center gap-6 rounded-2xl border border-border bg-gradient-to-br from-primary/10 via-background to-accent/10 px-6 py-16 text-center">
        <h2 className="font-heading max-w-2xl text-3xl font-semibold tracking-tight sm:text-4xl">
          Your next great find is one search away.
        </h2>
        <Button render={<Link href="/shop" />} size="lg" className="h-11 px-7">
          Search the catalog
          <ArrowRight aria-hidden="true" />
        </Button>
      </div>
    </section>
  );
}

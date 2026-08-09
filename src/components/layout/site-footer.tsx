import Link from "next/link";
import { Logo } from "@/components/brand/logo";
import { siteConfig } from "@/config/site";

export function SiteFooter() {
  const year = new Date().getFullYear();

  return (
    <footer className="border-t border-border bg-muted/40">
      <div className="container-px py-14">
        <div className="grid gap-10 md:grid-cols-[2fr_1fr_1fr_1fr]">
          <div className="max-w-sm space-y-4">
            <Logo />
            <p className="text-sm leading-relaxed text-muted-foreground">
              {siteConfig.tagline}
            </p>
          </div>

          <FooterColumn
            title="Shop"
            links={[
              { href: "/shop", label: "All products" },
              { href: "/shop/categories", label: "Categories" },
              { href: "/deals", label: "Deals" },
              { href: "/sellers", label: "Featured sellers" },
            ]}
          />
          <FooterColumn
            title="Account"
            links={[
              { href: "/account/orders", label: "Orders" },
              { href: "/account/wishlist", label: "Wishlist" },
              { href: "/account/addresses", label: "Addresses" },
              { href: "/account/settings", label: "Settings" },
            ]}
          />
          <FooterColumn
            title="Marketplace"
            links={[
              { href: "/seller", label: "Become a seller" },
              { href: "/support", label: "Support" },
              { href: "/about", label: "About" },
              { href: "/help", label: "Help center" },
            ]}
          />
        </div>

        <div className="mt-12 flex flex-col items-start justify-between gap-4 border-t border-border pt-6 text-xs text-muted-foreground sm:flex-row sm:items-center">
          <p>
            © {year} {siteConfig.company.legal}. All rights reserved.
          </p>
          <div className="flex gap-6">
            <Link href="/legal/terms" className="hover:text-foreground">
              Terms
            </Link>
            <Link href="/legal/privacy" className="hover:text-foreground">
              Privacy
            </Link>
            <Link href="/legal/returns" className="hover:text-foreground">
              Returns
            </Link>
          </div>
        </div>
      </div>
    </footer>
  );
}

function FooterColumn({
  title,
  links,
}: {
  title: string;
  links: { href: string; label: string }[];
}) {
  return (
    <nav aria-label={`${title} links`} className="space-y-3">
      <h3 className="text-sm font-semibold text-foreground">{title}</h3>
      <ul className="space-y-2.5">
        {links.map((link) => (
          <li key={link.href}>
            <Link
              href={link.href}
              className="text-sm text-muted-foreground transition-colors hover:text-foreground"
            >
              {link.label}
            </Link>
          </li>
        ))}
      </ul>
    </nav>
  );
}

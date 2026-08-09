import Link from "next/link";
import { Logo } from "@/components/brand/logo";
import { Button } from "@/components/ui/button";
import { ThemeToggle } from "@/components/layout/theme-toggle";
import { ShoppingCart, User } from "lucide-react";
import { siteConfig } from "@/config/site";

export function SiteHeader() {
  return (
    <header className="sticky top-0 z-50 border-b border-border bg-background/80 backdrop-blur-md">
      <div className="container-px flex h-16 items-center justify-between gap-4">
        <div className="flex items-center gap-8">
          <Logo />
          <nav
            aria-label="Main navigation"
            className="hidden items-center gap-1 md:flex"
          >
            {siteConfig.nav.main.map((item) => (
              <Button
                key={item.href}
                render={<Link href={item.href} />}
                variant="ghost"
                size="sm"
                className="text-muted-foreground hover:text-foreground"
              >
                {item.label}
              </Button>
            ))}
          </nav>
        </div>

        <div className="flex items-center gap-1">
          <ThemeToggle />
          <Button render={<Link href="/account" />} variant="ghost" size="icon-sm" aria-label="Account">
            <User />
          </Button>
          <Button render={<Link href="/cart" />} variant="ghost" size="icon-sm" aria-label="Cart">
            <ShoppingCart />
          </Button>
        </div>
      </div>
    </header>
  );
}

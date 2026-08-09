import Link from "next/link";
import { SearchX } from "lucide-react";
import { Button } from "@/components/ui/button";
import { EmptyState } from "@/components/shared/empty-state";

export default function NotFound() {
  return (
    <div className="container-px flex min-h-[60vh] items-center justify-center py-16">
      <EmptyState
        icon={SearchX}
        title="Page not found"
        description="The page you are looking for does not exist or may have been moved."
        action={
          <Button render={<Link href="/" />}>Back to home</Button>
        }
      />
    </div>
  );
}

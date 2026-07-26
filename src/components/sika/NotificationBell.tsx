import { useState } from "react";
import { Sheet, SheetContent, SheetHeader, SheetTitle, SheetTrigger } from "@/components/ui/sheet";
import { Button } from "@/components/ui/button";
import { Bell } from "lucide-react";
import { useNotifications } from "@/sika/useNotifications";
import { Badge } from "@/components/ui/badge";
import { ScrollArea } from "@/components/ui/scroll-area";
import { formatTime } from "@/sika/format";

const typeColors: Record<string, string> = {
  info: "bg-primary/15 text-primary",
  warning: "bg-accent/30 text-accent-foreground",
  payment: "bg-destructive/15 text-destructive",
  reminder: "bg-secondary text-secondary-foreground",
};

export function NotificationBell() {
  const { notifications, unreadCount, markRead, markAllRead } = useNotifications();
  const [open, setOpen] = useState(false);

  return (
    <Sheet open={open} onOpenChange={setOpen}>
      <SheetTrigger asChild>
        <Button type="button" variant="ghost" size="icon" className="relative h-10 w-10 rounded-full bg-primary-foreground/10 text-primary-foreground hover:bg-primary-foreground/15" aria-label="Notifications">
          <Bell className="h-5 w-5" />
          {unreadCount > 0 && (
            <span className="absolute -right-0.5 -top-0.5 grid h-5 min-w-5 place-items-center rounded-full bg-destructive px-1 text-[10px] font-extrabold text-destructive-foreground">
              {unreadCount > 9 ? "9+" : unreadCount}
            </span>
          )}
        </Button>
      </SheetTrigger>
      <SheetContent side="right" className="w-[min(24rem,100vw)] p-0">
        <SheetHeader className="border-b border-border px-4 py-3">
          <div className="flex items-center justify-between">
            <SheetTitle className="text-base">Nkra / Notifications</SheetTitle>
            {unreadCount > 0 && (
              <Button type="button" variant="ghost" size="sm" className="text-xs" onClick={markAllRead}>
                Kenkan nyinaa / Mark all read
              </Button>
            )}
          </div>
        </SheetHeader>
        <ScrollArea className="h-[calc(100dvh-4rem)]">
          {notifications.length === 0 ? (
            <div className="p-6 text-center text-sm text-muted-foreground">
              Nkra biara nni hɔ. / No notifications yet.
            </div>
          ) : (
            <div className="divide-y divide-border">
              {notifications.map((n) => (
                <button
                  key={n.id}
                  className={`w-full px-4 py-3 text-left transition ${n.read ? "opacity-60" : "bg-accent/5"}`}
                  onClick={() => { if (!n.read) markRead(n.id); }}
                >
                  <div className="flex items-start gap-2">
                    <Badge variant="secondary" className={`mt-0.5 shrink-0 text-[10px] ${typeColors[n.type] ?? ""}`}>
                      {n.type === "payment" ? "SIKA" : n.type === "warning" ? "KƆKƆ" : n.type === "reminder" ? "NKAE" : "INFO"}
                    </Badge>
                    <div className="min-w-0 flex-1">
                      <p className="text-sm font-semibold">{n.title}</p>
                      <p className="mt-0.5 text-xs text-muted-foreground">{n.body}</p>
                      <p className="mt-1 text-[10px] text-muted-foreground">{formatTime(n.created_at)}</p>
                    </div>
                    {!n.read && <span className="mt-1.5 h-2 w-2 shrink-0 rounded-full bg-primary" />}
                  </div>
                </button>
              ))}
            </div>
          )}
        </ScrollArea>
      </SheetContent>
    </Sheet>
  );
}

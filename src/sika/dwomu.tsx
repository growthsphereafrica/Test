import { createContext, PropsWithChildren, useCallback, useContext, useMemo, useState } from "react";

export type DwomuMediaItem = {
  id: string;
  name: string;
  file: File;
  url: string;
  kind: "image" | "video";
  createdAt: number;
};

type DwomuContextValue = {
  items: DwomuMediaItem[];
  addFiles: (files: FileList | null) => void;
  removeItem: (id: string) => void;
  renameItem: (id: string, name: string) => void;
  clearAll: () => void;
};

const DwomuContext = createContext<DwomuContextValue | null>(null);

export function DwomuProvider({ children }: PropsWithChildren) {
  const [items, setItems] = useState<DwomuMediaItem[]>([]);

  const addFiles = useCallback((files: FileList | null) => {
    if (!files || files.length === 0) return;

    const next: DwomuMediaItem[] = Array.from(files).map((file) => {
      const kind: DwomuMediaItem["kind"] = file.type.startsWith("video/") ? "video" : "image";
      const createdAt = Date.now();

      return {
        id: crypto.randomUUID(),
        name: kind === "video" ? "Dwomu video" : "Dwomu photo",
        file,
        url: URL.createObjectURL(file),
        kind,
        createdAt,
      };
    });

    setItems((prev) => [...next, ...prev]);
  }, []);

  const removeItem = useCallback((id: string) => {
    setItems((prev) => {
      const target = prev.find((p) => p.id === id);
      if (target) URL.revokeObjectURL(target.url);
      return prev.filter((p) => p.id !== id);
    });
  }, []);

  const renameItem = useCallback((id: string, name: string) => {
    const safe = name.trim();
    if (!safe) return;
    setItems((prev) => prev.map((p) => (p.id === id ? { ...p, name: safe } : p)));
  }, []);

  const clearAll = useCallback(() => {
    setItems((prev) => {
      prev.forEach((p) => URL.revokeObjectURL(p.url));
      return [];
    });
  }, []);

  const value = useMemo<DwomuContextValue>(
    () => ({ items, addFiles, removeItem, renameItem, clearAll }),
    [items, addFiles, removeItem, renameItem, clearAll]
  );

  return <DwomuContext.Provider value={value}>{children}</DwomuContext.Provider>;
}

export function useDwomu() {
  const ctx = useContext(DwomuContext);
  if (!ctx) throw new Error("useDwomu must be used within DwomuProvider");
  return ctx;
}

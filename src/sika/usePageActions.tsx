import { createContext, useCallback, useContext, useEffect, useMemo, useRef, useState } from "react";

export type PageAction = {
  key: string;
  label: string;
  action: () => void;
};

type Registration = { id: number; actions: PageAction[] };

type ApiContextType = {
  push: (actions: PageAction[]) => number;
  update: (id: number, actions: PageAction[]) => void;
  pop: (id: number) => void;
};

const ActionsContext = createContext<PageAction[]>([]);
const ApiContext = createContext<ApiContextType>({
  push: () => 0,
  update: () => {},
  pop: () => {},
});

let __nextRegistrationId = 1;

export function PageActionsProvider({ children }: { children: React.ReactNode }) {
  const [stack, setStack] = useState<Registration[]>([]);

  const push = useCallback((actions: PageAction[]) => {
    const id = __nextRegistrationId++;
    setStack((s) => [...s, { id, actions }]);
    return id;
  }, []);

  const update = useCallback((id: number, actions: PageAction[]) => {
    setStack((s) => s.map((r) => (r.id === id ? { ...r, actions } : r)));
  }, []);

  const pop = useCallback((id: number) => {
    setStack((s) => s.filter((r) => r.id !== id));
  }, []);

  const top = useMemo(() => stack[stack.length - 1]?.actions ?? [], [stack]);
  const api = useMemo(() => ({ push, update, pop }), [push, update, pop]);

  return (
    <ApiContext.Provider value={api}>
      <ActionsContext.Provider value={top}>{children}</ActionsContext.Provider>
    </ApiContext.Provider>
  );
}

export function usePageActions() {
  const actions = useContext(ActionsContext);
  const api = useContext(ApiContext);
  return { actions, ...api };
}

/**
 * Hook for pages/popups to register their local numbered actions.
 * Subscribes ONLY to the stable api (push/update/pop) so re-registration
 * doesn't cause re-renders of the consumer.
 */
export function useRegisterPageActions(actions: PageAction[], deps: any[] = []) {
  const { push, update, pop } = useContext(ApiContext);
  const idRef = useRef<number | null>(null);
  const actionsRef = useRef(actions);
  actionsRef.current = actions;

  useEffect(() => {
    if (idRef.current === null) {
      idRef.current = push(actionsRef.current);
    } else {
      update(idRef.current, actionsRef.current);
    }
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, deps);

  useEffect(() => {
    return () => {
      if (idRef.current !== null) {
        pop(idRef.current);
        idRef.current = null;
      }
    };
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, []);
}

import { useMemo, useState } from "react";
import type { Transaction } from "./types";

export type DateFilterPeriod = "month" | "year" | "all";

export function useDateFilter(txs: Transaction[]) {
  const [period, setPeriod] = useState<DateFilterPeriod>("month");
  const [selectedDate, setSelectedDate] = useState<Date>(new Date());

  const filtered = useMemo(() => {
    if (period === "all") return txs;

    return txs.filter((tx) => {
      const txDate = new Date(tx.createdAt);
      if (period === "month") {
        return (
          txDate.getMonth() === selectedDate.getMonth() &&
          txDate.getFullYear() === selectedDate.getFullYear()
        );
      }
      if (period === "year") {
        return txDate.getFullYear() === selectedDate.getFullYear();
      }
      return true;
    });
  }, [txs, period, selectedDate]);

  const periodLabel = useMemo(() => {
    if (period === "all") return "All Time";
    if (period === "year") return selectedDate.getFullYear().toString();
    return selectedDate.toLocaleDateString("en-GH", {
      month: "long",
      year: "numeric",
    });
  }, [period, selectedDate]);

  const canGoBack = useMemo(() => {
    if (period === "all") return false;
    return true;
  }, [period]);

  const canGoForward = useMemo(() => {
    if (period === "all") return false;
    const now = new Date();
    if (period === "year") {
      return selectedDate.getFullYear() < now.getFullYear();
    }
    if (period === "month") {
      return (
        selectedDate.getFullYear() < now.getFullYear() ||
        (selectedDate.getFullYear() === now.getFullYear() &&
          selectedDate.getMonth() < now.getMonth())
      );
    }
    return false;
  }, [period, selectedDate]);

  const goBack = () => {
    if (!canGoBack) return;
    const next = new Date(selectedDate);
    if (period === "month") {
      next.setMonth(next.getMonth() - 1);
    } else if (period === "year") {
      next.setFullYear(next.getFullYear() - 1);
    }
    setSelectedDate(next);
  };

  const goForward = () => {
    if (!canGoForward) return;
    const next = new Date(selectedDate);
    if (period === "month") {
      next.setMonth(next.getMonth() + 1);
    } else if (period === "year") {
      next.setFullYear(next.getFullYear() + 1);
    }
    setSelectedDate(next);
  };

  return {
    filtered,
    period,
    setPeriod,
    selectedDate,
    periodLabel,
    canGoBack,
    canGoForward,
    goBack,
    goForward,
  };
}

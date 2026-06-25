/**
 * Hook for loading expense categories from the backend.
 *
 * Categories used to be a hard-coded constant on the frontend; FEATURE-001
 * makes them dynamic, so the form now reads them from the API and can refetch
 * after a new one is created.
 */

import { useCallback, useEffect, useState } from "react";
import { fetchCategories } from "../services/api";

export interface Category {
  id: number;
  name: string;
}

export function useCategories() {
  const [categories, setCategories] = useState<Category[]>([]);
  const [loading, setLoading] = useState(true);

  const load = useCallback(async () => {
    setLoading(true);
    try {
      setCategories(await fetchCategories());
    } catch (error) {
      console.error("Failed to load categories:", error);
    } finally {
      setLoading(false);
    }
  }, []);

  useEffect(() => {
    load();
  }, [load]);

  return { categories, loading, refetch: load };
}

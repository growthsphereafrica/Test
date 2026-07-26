
CREATE POLICY "admins view all inventory" ON public.inventory_items
  FOR SELECT TO authenticated USING (public.has_role(auth.uid(), 'admin'));

CREATE POLICY "admins view all stock moves" ON public.stock_moves
  FOR SELECT TO authenticated USING (public.has_role(auth.uid(), 'admin'));

# gtk4, buildmode 2 (desktop-gnome): WITH introspection (Gtk-4.0 typelib for
# GNOME Shell/gjs) and the X11 backend (Mutter's X11 frames client,
# Xwayland apps). GStreamer media and CUPS printing stay off (GStreamer is
# built later in this layer). Mode 1 is the bootloader build.

# GTK's fix of 2026-10-06 (21d3eb76, "a11y: Return error for getChildAtIndex on
# the root"): an app crashed when a screen reader asked for a window that had
# just closed while the app has a hidden one.
patch -p1 <<'PATCH'
diff --git a/gtk/a11y/gtkatspiroot.c b/gtk/a11y/gtkatspiroot.c
index d8cb6fb0166..7ca2a288921 100644
--- a/gtk/a11y/gtkatspiroot.c
+++ b/gtk/a11y/gtkatspiroot.c
@@ -302,6 +302,7 @@ handle_accessible_method (GDBusConnection       *connection,
       g_variant_get (parameters, "(i)", &idx);
 
       GtkWidget *window = NULL;
+      GtkWidget *child = NULL;
       guint n_toplevels = g_list_model_get_n_items (self->toplevels);
       for (guint i = 0; i < n_toplevels; i++)
         {
@@ -313,15 +314,24 @@ handle_accessible_method (GDBusConnection       *connection,
             continue;
 
           if (real_idx == idx)
-            break;
+            {
+              child = window;
+              break;
+            }
 
           real_idx += 1;
         }
 
-      if (window == NULL)
-        return;
+      if (child == NULL)
+        {
+          g_dbus_method_invocation_return_error (invocation,
+                                                 G_IO_ERROR,
+                                                 G_IO_ERROR_INVALID_ARGUMENT,
+                                                 "No child with index %d", idx);
+          return;
+        }
 
-      GtkATContext *context = gtk_accessible_get_at_context (GTK_ACCESSIBLE (window));
+      GtkATContext *context = gtk_accessible_get_at_context (GTK_ACCESSIBLE (child));
 
       const char *name = g_dbus_connection_get_unique_name (self->connection);
       const char *path = gtk_at_spi_context_get_context_path (GTK_AT_SPI_CONTEXT (context));
PATCH

# SplashOS: a row that only scrolls sideways (the screenshots and shelves in
# the Store, Media) swallowed the wheel and the touchpad, so the page around
# it stopped scrolling as soon as the row came under the pointer. A scrolled
# window now leaves scrolling in a direction it does not have to the widgets
# around it, and so does its scrollbar.
patch -p1 <<'PATCH'
--- a/gtk/gtkscrolledwindow.c
+++ b/gtk/gtkscrolledwindow.c
@@ -193,6 +193,10 @@
 
 #define MAGIC_SCROLL_FACTOR 2.5
 
+/* Telling sideways from up-and-down scrolling */
+#define SCROLL_AXIS_DECAY 0.8
+#define SCROLL_AXIS_TIMEOUT_MS 150
+
 typedef struct _GtkScrolledWindowClass         GtkScrolledWindowClass;
 
 struct _GtkScrolledWindow
@@ -258,6 +262,7 @@
   guint    propagate_natural_width  : 1;
   guint    propagate_natural_height : 1;
   guint    smooth_scroll            : 1;
+  guint    scroll_unwanted          : 1;
 
   int      min_content_width;
   int      min_content_height;
@@ -289,6 +294,10 @@
 
   double                 unclamped_hadj_value;
   double                 unclamped_vadj_value;
+
+  double                 scroll_sum_x;
+  double                 scroll_sum_y;
+  guint32                scroll_time;
 } GtkScrolledWindowPrivate;
 
 enum {
@@ -1206,6 +1215,90 @@
   return scroll_step;
 }
 
+/* Whether a scroll goes in a direction this window can scroll in. If not it
+ * is left to the widgets around (or inside) this one: a row that scrolls
+ * sideways must not stop the page it is on. Touchpads are never exactly
+ * straight, so the last few events of a gesture decide together.
+ */
+static void
+update_scroll_unwanted (GtkScrolledWindow        *scrolled_window,
+                        double                    delta_x,
+                        double                    delta_y,
+                        GtkEventControllerScroll *scroll)
+{
+  GtkScrolledWindowPrivate *priv =
+    gtk_scrolled_window_get_instance_private (scrolled_window);
+  GtkEventController *controller = GTK_EVENT_CONTROLLER (scroll);
+  guint32 time = gtk_event_controller_get_current_event_time (controller);
+  gboolean may_h = may_hscroll (scrolled_window);
+  gboolean may_v = may_vscroll (scrolled_window);
+
+  if ((gtk_event_controller_get_current_event_state (controller) & GDK_SHIFT_MASK) != 0)
+    {
+      double delta = delta_x;
+
+      delta_x = delta_y;
+      delta_y = delta;
+    }
+
+  if (time - priv->scroll_time > SCROLL_AXIS_TIMEOUT_MS)
+    priv->scroll_sum_x = priv->scroll_sum_y = 0;
+
+  priv->scroll_time = time;
+  priv->scroll_sum_x = priv->scroll_sum_x * SCROLL_AXIS_DECAY + fabs (delta_x);
+  priv->scroll_sum_y = priv->scroll_sum_y * SCROLL_AXIS_DECAY + fabs (delta_y);
+
+  if (may_h && may_v)
+    priv->scroll_unwanted = FALSE;
+  else if (may_h)
+    priv->scroll_unwanted = priv->scroll_sum_x < priv->scroll_sum_y;
+  else if (may_v)
+    priv->scroll_unwanted = priv->scroll_sum_y < priv->scroll_sum_x;
+  else
+    priv->scroll_unwanted = TRUE;
+}
+
+/* A scrollbar takes scrolling in both directions. When the page moves, the
+ * bar of a row comes under the pointer and would take over: hand the scroll
+ * to the window around instead.
+ */
+static gboolean
+scroll_around_scrollbar (GtkScrolledWindow        *scrolled_window,
+                         double                    delta_x,
+                         double                    delta_y,
+                         GtkEventControllerScroll *scroll)
+{
+  GtkScrolledWindowPrivate *priv =
+    gtk_scrolled_window_get_instance_private (scrolled_window);
+  GtkWidget *target = gtk_event_controller_get_target (GTK_EVENT_CONTROLLER (scroll));
+  GtkWidget *around = GTK_WIDGET (scrolled_window);
+
+  if (target == NULL ||
+      !(gtk_widget_is_ancestor (target, priv->hscrollbar) || target == priv->hscrollbar ||
+        gtk_widget_is_ancestor (target, priv->vscrollbar) || target == priv->vscrollbar))
+    return GDK_EVENT_PROPAGATE;
+
+  while ((around = gtk_widget_get_parent (around)) != NULL)
+    {
+      GtkScrolledWindow *outer;
+      GtkScrolledWindowPrivate *outer_priv;
+
+      if (!GTK_IS_SCROLLED_WINDOW (around))
+        continue;
+
+      outer = GTK_SCROLLED_WINDOW (around);
+      outer_priv = gtk_scrolled_window_get_instance_private (outer);
+
+      if ((may_hscroll (outer) || may_vscroll (outer)) && !outer_priv->scroll_unwanted)
+        {
+          scrolled_window_scroll (outer, delta_x, delta_y, scroll);
+          return GDK_EVENT_STOP;
+        }
+    }
+
+  return GDK_EVENT_PROPAGATE;
+}
+
 static gboolean
 captured_scroll_cb (GtkEventControllerScroll *scroll,
                     double                    delta_x,
@@ -1221,6 +1314,11 @@
       !may_vscroll (scrolled_window))
     return GDK_EVENT_PROPAGATE;
 
+  update_scroll_unwanted (scrolled_window, delta_x, delta_y, scroll);
+
+  if (priv->scroll_unwanted)
+    return scroll_around_scrollbar (scrolled_window, delta_x, delta_y, scroll);
+
   if (priv->smooth_scroll)
     {
       scrolled_window_scroll (scrolled_window, delta_x, delta_y, scroll);
@@ -1415,6 +1513,10 @@
       !may_vscroll (scrolled_window))
     return GDK_EVENT_PROPAGATE;
 
+  /* decided in the capture phase */
+  if (priv->scroll_unwanted)
+    return GDK_EVENT_PROPAGATE;
+
   if (!priv->smooth_scroll)
     scrolled_window_scroll (scrolled_window, delta_x, delta_y, scroll);
 
@@ -1436,6 +1538,7 @@
                               double                    initial_vel_y,
                               GtkScrolledWindow        *scrolled_window)
 {
+  GtkScrolledWindowPrivate *priv = gtk_scrolled_window_get_instance_private (scrolled_window);
   GdkScrollUnit scroll_unit;
   gboolean shifted;
   GdkModifierType state;
@@ -1468,6 +1571,10 @@
       initial_vel_y *= MAGIC_SCROLL_FACTOR;
     }
 
+  /* the scroll was for another widget */
+  if (priv->scroll_unwanted)
+    initial_vel_x = initial_vel_y = 0;
+
   gtk_scrolled_window_decelerate (scrolled_window,
                                   initial_vel_x,
                                   initial_vel_y);
PATCH

# SplashOS: what the shell needs to show points to grab at the ends of selected
# text, and what screen readers miss as well: over the accessibility bus the
# selection of a label and a text view can be changed, and entries say where
# their characters are. Positions were counted in bytes in some places, and a
# text view only gave the place of the first letter.
patch -p1 <<'PATCH'
diff --git a/gtk/a11y/gtkatspitext.c b/gtk/a11y/gtkatspitext.c
index 0340692..de135f3 100644
--- a/gtk/a11y/gtkatspitext.c
+++ b/gtk/a11y/gtkatspitext.c
@@ -45,6 +45,10 @@
 
 #include <gio/gio.h>
 
+static gboolean accessible_text_select (GtkAccessible *accessible,
+                                        int            start,
+                                        int            end);
+
 static GtkAccessibleTextGranularity
 atspi_granularity_to_gtk (AtspiTextGranularity granularity)
 {
@@ -351,15 +355,47 @@ accessible_text_handle_method (GDBusConnection       *connection,
     }
   else if (g_strcmp0 (method_name, "AddSelection") == 0)
     {
-      g_dbus_method_invocation_return_error_literal (invocation, G_DBUS_ERROR, G_DBUS_ERROR_NOT_SUPPORTED, "");
+      int start, end;
+      gsize n_ranges;
+      GtkAccessibleTextRange *ranges = NULL;
+      gboolean ret;
+
+      g_variant_get (parameters, "(ii)", &start, &end);
+
+      ret = !gtk_accessible_text_get_selection (accessible_text, &n_ranges, &ranges) || n_ranges == 0;
+      ret = ret && accessible_text_select (accessible, start, end);
+      g_free (ranges);
+
+      g_dbus_method_invocation_return_value (invocation, g_variant_new ("(b)", ret));
     }
   else if (g_strcmp0 (method_name, "RemoveSelection") == 0)
     {
-      g_dbus_method_invocation_return_error_literal (invocation, G_DBUS_ERROR, G_DBUS_ERROR_NOT_SUPPORTED, "");
+      int num;
+      gsize n_ranges;
+      GtkAccessibleTextRange *ranges = NULL;
+      gboolean ret = FALSE;
+
+      g_variant_get (parameters, "(i)", &num);
+
+      if (num == 0 && gtk_accessible_text_get_selection (accessible_text, &n_ranges, &ranges) && n_ranges > 0)
+        {
+          int end = ranges[0].start + ranges[0].length;
+          ret = accessible_text_select (accessible, end, end);
+        }
+      g_free (ranges);
+
+      g_dbus_method_invocation_return_value (invocation, g_variant_new ("(b)", ret));
     }
   else if (g_strcmp0 (method_name, "SetSelection") == 0)
     {
-      g_dbus_method_invocation_return_error_literal (invocation, G_DBUS_ERROR, G_DBUS_ERROR_NOT_SUPPORTED, "");
+      int num, start, end;
+      gboolean ret;
+
+      g_variant_get (parameters, "(iii)", &num, &start, &end);
+
+      ret = num == 0 && accessible_text_select (accessible, start, end);
+
+      g_dbus_method_invocation_return_value (invocation, g_variant_new ("(b)", ret));
     }
   else if (g_strcmp0 (method_name, "GetCharacterExtents") == 0)
     {
@@ -512,6 +548,68 @@ gtk_editable_get_text_widget (GtkWidget *widget)
   return NULL;
 }
 
+/* Selects text in a widget that implements GtkAccessibleText */
+static gboolean
+accessible_text_select (GtkAccessible *accessible,
+                        int            start,
+                        int            end)
+{
+  if (GTK_IS_LABEL (accessible))
+    {
+      if (!gtk_label_get_selectable (GTK_LABEL (accessible)))
+        return FALSE;
+
+      gtk_label_select_region (GTK_LABEL (accessible), start, end);
+      return TRUE;
+    }
+  else if (GTK_IS_TEXT_VIEW (accessible))
+    {
+      GtkTextBuffer *buffer = gtk_text_view_get_buffer (GTK_TEXT_VIEW (accessible));
+      GtkTextIter from, to;
+
+      gtk_text_buffer_get_iter_at_offset (buffer, &from, start);
+      gtk_text_buffer_get_iter_at_offset (buffer, &to, end);
+      gtk_text_buffer_select_range (buffer, &to, &from);
+      return TRUE;
+    }
+  else if (GTK_IS_EDITABLE (accessible))
+    {
+      gtk_editable_select_region (GTK_EDITABLE (accessible), start, end);
+      return TRUE;
+    }
+
+  return FALSE;
+}
+
+/* The text of an editable is in a widget inside it */
+static void
+editable_return_extents (GtkAccessible         *accessible,
+                         int                    start,
+                         int                    end,
+                         AtspiCoordType         coords_type,
+                         GDBusMethodInvocation *invocation)
+{
+  GtkWidget *widget = GTK_WIDGET (accessible);
+  GtkWidget *text = GTK_WIDGET (gtk_editable_get_text_widget (widget));
+  graphene_rect_t extents;
+  graphene_point_t p;
+  int x, y;
+
+  if ((coords_type != ATSPI_COORD_TYPE_PARENT && coords_type != ATSPI_COORD_TYPE_WINDOW) ||
+      text == NULL ||
+      !gtk_accessible_text_get_extents (GTK_ACCESSIBLE_TEXT (text), start, end, &extents) ||
+      !gtk_widget_compute_point (text, widget, &extents.origin, &p))
+    {
+      g_dbus_method_invocation_return_error_literal (invocation, G_DBUS_ERROR, G_DBUS_ERROR_FAILED, "Failed to get extents");
+      return;
+    }
+
+  gtk_at_spi_translate_coordinates_from_accessible (accessible, coords_type, p.x, p.y, &x, &y);
+  g_dbus_method_invocation_return_value (invocation,
+                                         g_variant_new ("(iiii)", x, y, (int) extents.size.width, (int) extents.size.height));
+}
+
+
 static void
 editable_handle_method (GDBusConnection       *connection,
                         const gchar           *sender,
@@ -749,7 +847,23 @@ editable_handle_method (GDBusConnection       *connection,
     }
   else if (g_strcmp0 (method_name, "GetOffsetAtPoint") == 0)
     {
-      g_dbus_method_invocation_return_error_literal (invocation, G_DBUS_ERROR, G_DBUS_ERROR_NOT_SUPPORTED, "");
+      int x, y, nx, ny;
+      guint coords_type;
+      unsigned int offset;
+      graphene_point_t p;
+      GtkWidget *text = GTK_WIDGET (gtk_editable_get_text_widget (widget));
+
+      g_variant_get (parameters, "(iiu)", &x, &y, &coords_type);
+
+      gtk_at_spi_translate_coordinates_to_accessible (accessible, coords_type, x, y, &nx, &ny);
+
+      if ((coords_type != ATSPI_COORD_TYPE_PARENT && coords_type != ATSPI_COORD_TYPE_WINDOW) ||
+          text == NULL ||
+          !gtk_widget_compute_point (widget, text, &GRAPHENE_POINT_INIT (nx, ny), &p) ||
+          !gtk_accessible_text_get_offset (GTK_ACCESSIBLE_TEXT (text), &p, &offset))
+        g_dbus_method_invocation_return_error_literal (invocation, G_DBUS_ERROR, G_DBUS_ERROR_FAILED, "Could not determine offset");
+      else
+        g_dbus_method_invocation_return_value (invocation, g_variant_new ("(i)", (int) offset));
     }
   else if (g_strcmp0 (method_name, "GetNSelections") == 0)
     {
@@ -851,11 +965,19 @@ editable_handle_method (GDBusConnection       *connection,
     }
   else if (g_strcmp0 (method_name, "GetCharacterExtents") == 0)
     {
-      g_dbus_method_invocation_return_error_literal (invocation, G_DBUS_ERROR, G_DBUS_ERROR_NOT_SUPPORTED, "");
+      int offset;
+      guint coords_type;
+
+      g_variant_get (parameters, "(iu)", &offset, &coords_type);
+      editable_return_extents (accessible, offset, offset + 1, coords_type, invocation);
     }
   else if (g_strcmp0 (method_name, "GetRangeExtents") == 0)
     {
-      g_dbus_method_invocation_return_error_literal (invocation, G_DBUS_ERROR, G_DBUS_ERROR_NOT_SUPPORTED, "");
+      int start, end;
+      guint coords_type;
+
+      g_variant_get (parameters, "(iiu)", &start, &end, &coords_type);
+      editable_return_extents (accessible, start, end, coords_type, invocation);
     }
   else if (g_strcmp0 (method_name, "GetBoundedRanges") == 0)
     {
diff --git a/gtk/gtklabel.c b/gtk/gtklabel.c
index ae74f06..8dd7cc1 100644
--- a/gtk/gtklabel.c
+++ b/gtk/gtklabel.c
@@ -6358,17 +6358,20 @@ gtk_label_accessible_text_get_extents (GtkAccessibleText *self,
   GtkLabel *label = GTK_LABEL (self);
   PangoLayout *layout;
   const char *text;
+  unsigned int length;
   float lx, ly;
   cairo_region_t *range_clip;
   cairo_rectangle_int_t clip_rect;
   int range[2];
 
+  gtk_label_ensure_layout (label);
   layout = label->layout;
   text = label->text;
+  length = g_utf8_strlen (text, -1);
   get_layout_location (label, &lx, &ly);
 
-  range[0] = g_utf8_pointer_to_offset (text, text + start);
-  range[1] = g_utf8_pointer_to_offset (text, text + end);
+  range[0] = g_utf8_offset_to_pointer (text, MIN (start, length)) - text;
+  range[1] = g_utf8_offset_to_pointer (text, MIN (end, length)) - text;
 
   range_clip = gdk_pango_layout_get_clip_region (layout, lx, ly, range, 1);
   cairo_region_get_extents (range_clip, &clip_rect);
@@ -6390,8 +6393,8 @@ gtk_label_accessible_text_get_offset (GtkAccessibleText      *self,
   GtkLabel *label = GTK_LABEL (self);
   int index;
 
-  if (!get_layout_index (label, roundf (point->x), roundf (point->y), &index))
-    return FALSE;
+  /* beside the text it is the nearest character */
+  get_layout_index (label, roundf (point->x), roundf (point->y), &index);
 
   *offset = (unsigned int) g_utf8_pointer_to_offset (label->text, label->text + index);
 
diff --git a/gtk/gtktext.c b/gtk/gtktext.c
index 11d342c..ce72483 100644
--- a/gtk/gtktext.c
+++ b/gtk/gtktext.c
@@ -7707,17 +7707,19 @@ gtk_text_accessible_text_get_extents (GtkAccessibleText *self,
 {
   PangoLayout *layout = gtk_text_get_layout (GTK_TEXT (self));
   const char *text;
+  unsigned int length;
   int lx, ly;
   int range[2];
   cairo_region_t *range_clip;
   cairo_rectangle_int_t clip_rect;
 
   layout = gtk_text_get_layout (GTK_TEXT (self));
-  text = gtk_entry_buffer_get_text (get_buffer (GTK_TEXT (self)));
+  text = pango_layout_get_text (layout);
+  length = g_utf8_strlen (text, -1);
   get_layout_position (GTK_TEXT (self), &lx, &ly);
 
-  range[0] = g_utf8_pointer_to_offset (text, text + start);
-  range[1] = g_utf8_pointer_to_offset (text, text + end);
+  range[0] = g_utf8_offset_to_pointer (text, MIN (start, length)) - text;
+  range[1] = g_utf8_offset_to_pointer (text, MIN (end, length)) - text;
 
   range_clip = gdk_pango_layout_get_clip_region (layout, lx, ly, range, 1);
   cairo_region_get_extents (range_clip, &clip_rect);
@@ -7737,14 +7739,9 @@ gtk_text_accessible_text_get_offset (GtkAccessibleText      *self,
                                      unsigned int           *offset)
 {
   int lx;
-  int index;
-  const char *text;
 
   gtk_text_get_layout_offsets (GTK_TEXT (self), &lx, NULL);
-  index = gtk_text_find_position (GTK_TEXT (self), point->x - lx);
-  text = gtk_entry_buffer_get_text (get_buffer (GTK_TEXT (self)));
-
-  *offset = (unsigned int) g_utf8_pointer_to_offset (text, text + index);
+  *offset = (unsigned int) gtk_text_find_position (GTK_TEXT (self), point->x - lx);
 
   return TRUE;
 }
diff --git a/gtk/gtktextview.c b/gtk/gtktextview.c
index 509fc8a..3bcfa2a 100644
--- a/gtk/gtktextview.c
+++ b/gtk/gtktextview.c
@@ -10834,31 +10834,62 @@ gtk_text_view_accessible_text_get_extents (GtkAccessibleText *self,
 {
   GtkTextBuffer *buffer;
   GtkTextIter start_iter, end_iter;
-  cairo_region_t *region;
   GdkRectangle rect;
+  int left, right, top, bottom;
 
   buffer = get_buffer (GTK_TEXT_VIEW (self));
   gtk_text_buffer_get_iter_at_offset (buffer, &start_iter, start);
   gtk_text_buffer_get_iter_at_offset (buffer, &end_iter, end);
 
-  region = cairo_region_create ();
-  do
+  gtk_text_view_get_iter_location (GTK_TEXT_VIEW (self), &start_iter, &rect);
+  left = right = rect.x;
+  top = rect.y;
+  bottom = rect.y + rect.height;
+
+  /* the part of the range on each line */
+  while (gtk_text_iter_compare (&start_iter, &end_iter) < 0)
     {
+      GtkTextIter line_end = start_iter;
+      GdkRectangle to;
+
+      if (!gtk_text_iter_ends_line (&line_end))
+        gtk_text_iter_forward_to_line_end (&line_end);
+      if (gtk_text_iter_compare (&line_end, &end_iter) > 0)
+        line_end = end_iter;
+
       gtk_text_view_get_iter_location (GTK_TEXT_VIEW (self), &start_iter, &rect);
-      cairo_region_union_rectangle (region, &rect);
+      gtk_text_view_get_iter_location (GTK_TEXT_VIEW (self), &line_end, &to);
 
-      gtk_text_iter_forward_to_line_end (&start_iter);
-      gtk_text_iter_order (&start_iter, &end_iter);
+      if (gtk_text_iter_get_offset (&line_end) - gtk_text_iter_get_offset (&start_iter) == 1)
+        {
+          /* one character: what follows can be on the next line */
+          to = rect;
+          to.x += rect.width;
+        }
+      else if (rect.y != to.y)
+        {
+          /* it is wrapped: all of the width */
+          GdkRectangle visible;
+
+          gtk_text_view_get_visible_rect (GTK_TEXT_VIEW (self), &visible);
+          left = MIN (left, visible.x);
+          right = MAX (right, visible.x + visible.width);
+        }
 
-      gtk_text_view_get_iter_location (GTK_TEXT_VIEW (self), &end_iter, &rect);
-      cairo_region_union_rectangle (region, &rect);
+      left = MIN (left, MIN (rect.x, to.x));
+      right = MAX (right, MAX (rect.x, to.x));
+      top = MIN (top, MIN (rect.y, to.y));
+      bottom = MAX (bottom, MAX (rect.y + rect.height, to.y + to.height));
 
-      gtk_text_iter_forward_line (&start_iter);
+      start_iter = line_end;
+      if (!gtk_text_iter_forward_line (&start_iter))
+        break;
     }
-  while (gtk_text_iter_compare (&start_iter, &end_iter) < 0);
 
-  cairo_region_get_extents (region, &rect);
-  cairo_region_destroy (region);
+  rect.x = left;
+  rect.y = top;
+  rect.width = right - left;
+  rect.height = bottom - top;
 
   gtk_text_view_buffer_to_window_coords (GTK_TEXT_VIEW (self),
                                          GTK_TEXT_WINDOW_TEXT,
@@ -10889,8 +10920,8 @@ gtk_text_view_accessible_text_get_offset (GtkAccessibleText      *self,
   _widget_to_text_surface_coords (text_view, &x, &y);
   gtk_text_view_window_to_buffer_coords (text_view, GTK_TEXT_WINDOW_TEXT, x, y, &x, &y);
 
-  if (!gtk_text_view_get_iter_at_location (text_view, &iter, x, y))
-    return FALSE;
+  /* beside the text it is the nearest character */
+  gtk_text_view_get_iter_at_location (text_view, &iter, x, y);
 
   *offset = gtk_text_iter_get_offset (&iter);
 
PATCH

meson setup build-gnome \
    --prefix=/usr \
    --buildtype=release \
    -Dbuild-demos=false \
    -Dbuild-examples=false \
    -Dbuild-testsuite=false \
    -Dbuild-tests=false \
    -Dintrospection=enabled \
    -Ddocumentation=false \
    -Dman-pages=false \
    -Dvulkan=disabled \
    -Dbroadway-backend=false \
    -Dx11-backend=true \
    -Dwayland-backend=true \
    -Dmedia-gstreamer=disabled \
    -Dprint-cpdb=disabled \
    -Dprint-cups=disabled \
    -Dcloudproviders=disabled

ninja -C build-gnome
ninja -C build-gnome install

gtk4-update-icon-cache -qtf /usr/share/icons/hicolor || true
glib-compile-schemas /usr/share/glib-2.0/schemas

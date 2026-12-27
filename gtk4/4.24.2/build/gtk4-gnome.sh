# gtk4, buildmode 2 (desktop-gnome): WITH introspection (Gtk-4.0 typelib for
# GNOME Shell/gjs) and the X11 backend (Mutter's X11 frames client,
# Xwayland apps). GStreamer media and CUPS printing stay off (GStreamer is
# built later in this layer). Mode 1 is the bootloader build.

# SplashOS: a row that only scrolls sideways (the screenshots and shelves in
# the Store, Media) swallowed the wheel and the touchpad, so the page around
# it stopped scrolling as soon as the row came under the pointer. A scrolled
# window now leaves scrolling in a direction it does not have to the widgets
# around it, and so does its scrollbar.
patch -p1 <<'PATCH'
--- a/gtk/gtkscrolledwindow.c
+++ b/gtk/gtkscrolledwindow.c
@@ -200,6 +200,10 @@
 
 #define MAGIC_SCROLL_FACTOR 2.5
 
+/* Telling sideways from up-and-down scrolling */
+#define SCROLL_AXIS_DECAY 0.8
+#define SCROLL_AXIS_TIMEOUT_MS 150
+
 typedef struct _GtkScrolledWindowClass         GtkScrolledWindowClass;
 
 struct _GtkScrolledWindow
@@ -266,6 +270,7 @@
   guint    propagate_natural_height : 1;
   guint    smooth_scroll            : 1;
   guint    scrolling                : 1;
+  guint    scroll_unwanted          : 1;
 
   int      min_content_width;
   int      min_content_height;
@@ -300,6 +305,10 @@
 
   double                 unclamped_hadj_value;
   double                 unclamped_vadj_value;
+
+  double                 scroll_sum_x;
+  double                 scroll_sum_y;
+  guint32                scroll_time;
 } GtkScrolledWindowPrivate;
 
 enum {
@@ -1228,6 +1237,96 @@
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
+          if (priv->smooth_scroll)
+            {
+              outer_priv->scrolling = TRUE;
+              outer_priv->scrolling_modifiers =
+                gtk_event_controller_get_current_event_state (GTK_EVENT_CONTROLLER (scroll));
+            }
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
@@ -1249,6 +1348,14 @@
       gtk_event_controller_get_current_event_state (GTK_EVENT_CONTROLLER (scroll)))
     priv->scrolling = FALSE;
 
+  update_scroll_unwanted (scrolled_window, delta_x, delta_y, scroll);
+
+  if (priv->scroll_unwanted)
+    {
+      priv->scrolling = FALSE;
+      return scroll_around_scrollbar (scrolled_window, delta_x, delta_y, scroll);
+    }
+
   if (!priv->scrolling)
     return GDK_EVENT_PROPAGATE;
 
@@ -1462,6 +1569,10 @@
       !may_vscroll (scrolled_window))
     return GDK_EVENT_PROPAGATE;
 
+  /* decided in the capture phase */
+  if (priv->scroll_unwanted)
+    return GDK_EVENT_PROPAGATE;
+
   if (!priv->scrolling)
     {
       if (scrolled_window_scroll (scrolled_window, delta_x, delta_y, scroll))
PATCH

# SplashOS: what the shell needs to show points to grab at the ends of selected
# text, and what screen readers miss as well: over the accessibility bus
# entries say where their characters are. Positions were counted in bytes in
# some places, and the place of a piece of text in a text view was wrong when
# it is on more than one line.
patch -p1 <<'PATCH'
diff --git a/gtk/a11y/gtkatspitext.c b/gtk/a11y/gtkatspitext.c
index 7d66a63..17c1fe6 100644
--- a/gtk/a11y/gtkatspitext.c
+++ b/gtk/a11y/gtkatspitext.c
@@ -450,7 +450,7 @@ accessible_text_handle_method (GDBusConnection       *connection,
           return;
         }
 
-      if (!gtk_accessible_text_get_extents (accessible_text, offset, offset, &extents))
+      if (!gtk_accessible_text_get_extents (accessible_text, offset, offset + 1, &extents))
         {
           g_dbus_method_invocation_return_error_literal (invocation,
                                                          G_DBUS_ERROR,
@@ -580,6 +580,35 @@ gtk_editable_get_text_widget (GtkWidget *widget)
   return NULL;
 }
 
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
@@ -801,7 +830,23 @@ editable_handle_method (GDBusConnection       *connection,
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
@@ -903,11 +948,19 @@ editable_handle_method (GDBusConnection       *connection,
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
index 7794033..9d7dd59 100644
--- a/gtk/gtklabel.c
+++ b/gtk/gtklabel.c
@@ -6465,17 +6465,19 @@ gtk_label_accessible_text_get_extents (GtkAccessibleText *self,
   GtkLabel *label = GTK_LABEL (self);
   PangoLayout *layout;
   const char *text;
+  unsigned int length;
   float lx, ly;
   cairo_region_t *range_clip;
   cairo_rectangle_int_t clip_rect;
   int range[2];
 
   text = label->text;
+  length = g_utf8_strlen (text, -1);
   gtk_label_get_layout_location (label, &lx, &ly);
   layout = label->layout;
 
-  range[0] = g_utf8_pointer_to_offset (text, text + start);
-  range[1] = g_utf8_pointer_to_offset (text, text + end);
+  range[0] = g_utf8_offset_to_pointer (text, MIN (start, length)) - text;
+  range[1] = g_utf8_offset_to_pointer (text, MIN (end, length)) - text;
 
   range_clip = gdk_pango_layout_get_clip_region (layout, lx, ly, range, 1);
   cairo_region_get_extents (range_clip, &clip_rect);
@@ -6497,8 +6499,8 @@ gtk_label_accessible_text_get_offset (GtkAccessibleText      *self,
   GtkLabel *label = GTK_LABEL (self);
   int index;
 
-  if (!get_layout_index (label, roundf (point->x), roundf (point->y), &index))
-    return FALSE;
+  /* beside the text it is the nearest character */
+  get_layout_index (label, roundf (point->x), roundf (point->y), &index);
 
   *offset = (unsigned int) g_utf8_pointer_to_offset (label->text, label->text + index);
 
diff --git a/gtk/gtktext.c b/gtk/gtktext.c
index c250ed6..17a863a 100644
--- a/gtk/gtktext.c
+++ b/gtk/gtktext.c
@@ -7855,7 +7855,6 @@ gtk_text_accessible_text_get_extents (GtkAccessibleText *self,
                                       graphene_rect_t   *extents)
 {
   PangoLayout *layout;
-  GtkEntryBuffer *buffer;
   const char *text;
   unsigned int length;
   int lx, ly;
@@ -7863,17 +7862,16 @@ gtk_text_accessible_text_get_extents (GtkAccessibleText *self,
   cairo_region_t *range_clip;
   cairo_rectangle_int_t clip_rect;
 
-  buffer = get_buffer (GTK_TEXT (self));
-  length = gtk_entry_buffer_get_length (buffer);
-  if (start >= length || end >= length)
+  layout = gtk_text_get_layout (GTK_TEXT (self));
+  text = pango_layout_get_text (layout);
+  length = g_utf8_strlen (text, -1);
+  if (start >= length)
     return FALSE;
 
-  layout = gtk_text_get_layout (GTK_TEXT (self));
-  text = gtk_entry_buffer_get_text (buffer);
   get_layout_position (GTK_TEXT (self), &lx, &ly);
 
-  range[0] = g_utf8_pointer_to_offset (text, text + start);
-  range[1] = g_utf8_pointer_to_offset (text, text + end);
+  range[0] = g_utf8_offset_to_pointer (text, MIN (start, length)) - text;
+  range[1] = g_utf8_offset_to_pointer (text, MIN (end, length)) - text;
 
   range_clip = gdk_pango_layout_get_clip_region (layout, lx, ly, range, 1);
   cairo_region_get_extents (range_clip, &clip_rect);
@@ -7893,14 +7891,9 @@ gtk_text_accessible_text_get_offset (GtkAccessibleText      *self,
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
index f38e047..63b3a4c 100644
--- a/gtk/gtktextview.c
+++ b/gtk/gtktextview.c
@@ -10908,31 +10908,62 @@ gtk_text_view_accessible_text_get_extents (GtkAccessibleText *self,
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
@@ -10963,8 +10994,8 @@ gtk_text_view_accessible_text_get_offset (GtkAccessibleText      *self,
   _widget_to_text_surface_coords (text_view, &x, &y);
   gtk_text_view_window_to_buffer_coords (text_view, GTK_TEXT_WINDOW_TEXT, x, y, &x, &y);
 
-  if (!gtk_text_view_get_iter_at_location (text_view, &iter, x, y))
-    return FALSE;
+  /* beside the text it is the nearest character */
+  gtk_text_view_get_iter_at_location (text_view, &iter, x, y);
 
   *offset = gtk_text_iter_get_offset (&iter);
 
PATCH

# SplashOS: places on the accessibility bus left out the padding of the widgets
# around a text, so in entries and entry rows the points at selected text were
# 8 to 20 pixels too far to the left, and dragging them was off as much.
patch -p1 <<'PATCH'
--- a/gtk/a11y/gtkatspicomponent.c
+++ b/gtk/a11y/gtkatspicomponent.c
@@ -18,6 +18,8 @@
  * License along with this library; if not, see <http://www.gnu.org/licenses/>.
  */
 
+#include <math.h>
+
 #include "config.h"
 
 #include "gtkatspicomponentprivate.h"
@@ -76,6 +78,24 @@
   return result;
 }
 
+/* The corner of an accessible in its own coordinates: outside its padding */
+static void
+get_corner (GtkAccessible *accessible,
+            int           *x,
+            int           *y)
+{
+  graphene_rect_t bounds;
+
+  *x = *y = 0;
+
+  if (GTK_IS_WIDGET (accessible) &&
+      gtk_widget_compute_bounds (GTK_WIDGET (accessible), GTK_WIDGET (accessible), &bounds))
+    {
+      *x = floorf (bounds.origin.x);
+      *y = floorf (bounds.origin.y);
+    }
+}
+
 static void
 component_handle_method (GDBusConnection       *connection,
                          const gchar           *sender,
@@ -146,7 +166,8 @@
 
       g_variant_get (parameters, "(u)", &coordtype);
 
-      gtk_at_spi_translate_coordinates_from_accessible (accessible, coordtype, 0, 0, &x, &y);
+      get_corner (accessible, &x, &y);
+      gtk_at_spi_translate_coordinates_from_accessible (accessible, coordtype, x, y, &x, &y);
 
       g_dbus_method_invocation_return_value (invocation, g_variant_new ("((iiii))", x, y, width, height));
     }
@@ -157,7 +178,8 @@
 
       g_variant_get (parameters, "(u)", &coordtype);
 
-      gtk_at_spi_translate_coordinates_from_accessible (accessible, coordtype, 0, 0, &x, &y);
+      get_corner (accessible, &x, &y);
+      gtk_at_spi_translate_coordinates_from_accessible (accessible, coordtype, x, y, &x, &y);
 
       g_dbus_method_invocation_return_value (invocation, g_variant_new ("(ii)", x, y));
     }
--- a/gtk/a11y/gtkatspiutils.c
+++ b/gtk/a11y/gtkatspiutils.c
@@ -22,6 +22,8 @@
 
 #include "gtkatspiutilsprivate.h"
 
+#include <math.h>
+
 #include "gtkenums.h"
 #include "gtkscrolledwindow.h"
 
@@ -369,6 +371,65 @@
 }
 
 
+/* Where the coordinates of an accessible start, in those of its parent. A widget
+ * counts from inside its padding, but its bounds are around that: adding up
+ * bounds loses the padding of every widget on the way to the window.
+ */
+static gboolean
+get_origin (GtkAccessible *accessible,
+            float         *x,
+            float         *y)
+{
+  int bx, by, width, height;
+
+  if (!gtk_accessible_get_bounds (accessible, &bx, &by, &width, &height))
+    return FALSE;
+
+  *x = bx;
+  *y = by;
+
+  if (GTK_IS_WIDGET (accessible))
+    {
+      GtkWidget *widget = GTK_WIDGET (accessible);
+      GtkWidget *parent = gtk_widget_get_parent (widget);
+      graphene_point_t p;
+
+      if (parent == NULL)
+        {
+          /* these bounds are in its own coordinates */
+          *x = -bx;
+          *y = -by;
+        }
+      else if (gtk_widget_compute_point (widget, parent, &GRAPHENE_POINT_INIT (0, 0), &p))
+        {
+          *x = p.x;
+          *y = p.y;
+        }
+    }
+
+  return TRUE;
+}
+
+/* The next one on the way to the window. A page of a GtkStack, a notebook or a
+ * tab view is no widget, and says it is where its child is: the child was
+ * counted in its parent widget already, so the page would count that twice.
+ */
+static GtkAccessible *
+get_outer (GtkAccessible *accessible)
+{
+  GtkAccessible *parent = gtk_accessible_get_accessible_parent (accessible);
+
+  while (parent != NULL && GTK_IS_WIDGET (accessible) && !GTK_IS_WIDGET (parent))
+    {
+      GtkAccessible *page = parent;
+
+      parent = gtk_accessible_get_accessible_parent (page);
+      g_object_unref (page);
+    }
+
+  return parent;
+}
+
 void
 gtk_at_spi_translate_coordinates_to_accessible (GtkAccessible  *accessible,
                                                 AtspiCoordType  coordtype,
@@ -378,7 +439,7 @@
                                                 int            *yo)
 {
   GtkAccessible *parent;
-  int x, y, width, height;
+  float x, y, sum_x, sum_y;
 
   if (coordtype == ATSPI_COORD_TYPE_SCREEN)
     {
@@ -387,7 +448,7 @@
       return;
     }
 
-  if (!gtk_accessible_get_bounds (accessible, &x, &y, &width, &height))
+  if (!get_origin (accessible, &x, &y))
     {
       *xo = xi;
       *yo = yi;
@@ -395,8 +456,10 @@
     }
 
   /* Transform coords to our parent, we will need that in any case */
-  *xo = xi - x;
-  *yo = yi - y;
+  sum_x = x;
+  sum_y = y;
+  *xo = xi - (int) roundf (sum_x);
+  *yo = yi - (int) roundf (sum_y);
 
   /* If that's what the caller requested, we're done */
   if (coordtype == ATSPI_COORD_TYPE_PARENT)
@@ -404,16 +467,18 @@
 
   if (coordtype == ATSPI_COORD_TYPE_WINDOW)
     {
-      parent = gtk_accessible_get_accessible_parent (accessible);
+      parent = get_outer (accessible);
       while (parent != NULL)
         {
           g_object_unref (parent);
 
-          if (gtk_accessible_get_bounds (parent, &x, &y, &width, &height))
+          if (get_origin (parent, &x, &y))
             {
-              *xo = *xo - x;
-              *yo = *yo - y;
-              parent = gtk_accessible_get_accessible_parent (parent);
+              sum_x += x;
+              sum_y += y;
+              *xo = xi - (int) roundf (sum_x);
+              *yo = yi - (int) roundf (sum_y);
+              parent = get_outer (parent);
             }
           else
             break;
@@ -432,7 +497,7 @@
                                                   int               *yo)
 {
   GtkAccessible *parent;
-  int x, y, width, height;
+  float x, y, sum_x, sum_y;
 
   if (coordtype == ATSPI_COORD_TYPE_SCREEN)
     {
@@ -441,7 +506,7 @@
       return;
     }
 
-  if (!gtk_accessible_get_bounds (accessible, &x, &y, &width, &height))
+  if (!get_origin (accessible, &x, &y))
     {
       *xo = xi;
       *yo = yi;
@@ -449,8 +514,10 @@
     }
 
   /* Transform coords to our parent, we will need that in any case */
-  *xo = xi + x;
-  *yo = yi + y;
+  sum_x = x;
+  sum_y = y;
+  *xo = xi + (int) roundf (sum_x);
+  *yo = yi + (int) roundf (sum_y);
 
   /* If that's what the caller requested, we're done */
   if (coordtype == ATSPI_COORD_TYPE_PARENT)
@@ -458,16 +525,18 @@
 
   if (coordtype == ATSPI_COORD_TYPE_WINDOW)
     {
-      parent = gtk_accessible_get_accessible_parent (accessible);
+      parent = get_outer (accessible);
       while (parent != NULL)
         {
           g_object_unref (parent);
 
-          if (gtk_accessible_get_bounds (parent, &x, &y, &width, &height))
+          if (get_origin (parent, &x, &y))
             {
-              *xo = *xo + x;
-              *yo = *yo + y;
-              parent = gtk_accessible_get_accessible_parent (parent);
+              sum_x += x;
+              sum_y += y;
+              *xo = xi + (int) roundf (sum_x);
+              *yo = yi + (int) roundf (sum_y);
+              parent = get_outer (parent);
             }
           else
             break;
PATCH

# SplashOS: colored icons in SVG are drawn once and kept as a picture, as GTK
# did until 4.20. Since then every frame draws them again, with their blurred
# shadows: without a graphics card the overview went from 10 to 76 ms a frame.
patch -p1 <<'PATCH'
--- a/gtk/gtkiconpaintable.c
+++ b/gtk/gtkiconpaintable.c
@@ -208,6 +208,59 @@
 }
 
 /* }}} */
+/* {{{ Drawing vector icons once */
+
+/* The picture of a colored vector icon, at least width x height large */
+static GdkTexture *
+icon_ensure_drawn (GtkIconPaintable *icon,
+                   GdkPaintable     *paintable,
+                   double            width,
+                   double            height)
+{
+  double needed = MAX (width, height) * icon->desired_scale;
+  double size = icon->desired_size * icon->desired_scale;
+  GtkSnapshot *snapshot;
+  GskRenderNode *node;
+  cairo_surface_t *surface;
+  int w, h;
+
+  if (icon->drawn != NULL &&
+      MAX (gdk_texture_get_width (icon->drawn), gdk_texture_get_height (icon->drawn)) >= floor (needed))
+    return icon->drawn;
+
+  /* some room, for an icon that grows */
+  if (needed > size)
+    size = needed * 1.25;
+
+  w = MAX (1, ceil (size * width / MAX (width, height)));
+  h = MAX (1, ceil (size * height / MAX (width, height)));
+  if (w > 2048 || h > 2048)
+    return NULL;
+
+  snapshot = gtk_snapshot_new ();
+  gdk_paintable_snapshot (paintable, snapshot, w, h);
+  node = gtk_snapshot_free_to_node (snapshot);
+  if (node == NULL)
+    return NULL;
+
+  surface = cairo_image_surface_create (CAIRO_FORMAT_ARGB32, w, h);
+  if (cairo_surface_status (surface) == CAIRO_STATUS_SUCCESS)
+    {
+      cairo_t *cr = cairo_create (surface);
+
+      gsk_render_node_draw (node, cr);
+      cairo_destroy (cr);
+      g_clear_object (&icon->drawn);
+      icon->drawn = gdk_texture_new_for_surface (surface);
+    }
+
+  cairo_surface_destroy (surface);
+  gsk_render_node_unref (node);
+
+  return icon->drawn;
+}
+
+/* }}} */
 /* {{{ GtkSymbolicPaintable implementation */
 
 static void
@@ -220,15 +273,26 @@
                                          double                weight)
 {
   GtkIconPaintable *icon = GTK_ICON_PAINTABLE (paintable);
+  GdkTexture *drawn = NULL;
   GdkPaintable *p;
 
   p = gtk_icon_paintable_ensure_paintable (icon);
 
+  /* GtkSvg is a symbolic paintable too, also for a colored icon */
+  if (!icon->is_symbolic && !GDK_IS_TEXTURE (p) && width > 0 && height > 0)
+    drawn = icon_ensure_drawn (icon, p, width, height);
+
   gtk_snapshot_push_debug (snapshot, "GtkIconPaintable %s (%s)",
                            icon->filename ? icon->filename : icon->icon_name,
                            GDK_IS_TEXTURE (p) ? "texture" : "svg");
 
-  if (GTK_IS_SYMBOLIC_PAINTABLE (p))
+  if (drawn)
+    gtk_snapshot_append_scaled_texture (snapshot, drawn,
+                                        gdk_texture_get_width (drawn) >= 2 * width * icon->desired_scale
+                                          ? GSK_SCALING_FILTER_TRILINEAR
+                                          : GSK_SCALING_FILTER_LINEAR,
+                                        &GRAPHENE_RECT_INIT (0, 0, width, height));
+  else if (GTK_IS_SYMBOLIC_PAINTABLE (p))
     gtk_symbolic_paintable_snapshot_with_weight (GTK_SYMBOLIC_PAINTABLE (p),
                                                  snapshot,
                                                  width, height,
@@ -369,6 +433,7 @@
 
   g_clear_object (&icon->loadable);
   g_clear_object (&icon->paintable);
+  g_clear_object (&icon->drawn);
 
   g_mutex_clear (&icon->texture_lock);
 
--- a/gtk/gtkiconpaintableprivate.h
+++ b/gtk/gtkiconpaintableprivate.h
@@ -44,6 +44,9 @@
   GdkPaintable *paintable;
   double width;
   double height;
+
+  /* A colored vector icon, drawn once. Main thread only */
+  GdkTexture *drawn;
 };
 
 GtkIconPaintable *gtk_icon_paintable_new_for_texture (GdkTexture *texture,
PATCH

# SplashOS: a crash (Settings, the Registry page) when the widget with the
# focus was removed and a label with selectable text or links got the focus
# next: the removed widget is freed as soon as the focus leaves it, and the
# label looked at it after that. Ask before, as GtkText does.
patch -p1 <<'PATCH'
--- a/gtk/gtklabel.c
+++ b/gtk/gtklabel.c
@@ -1714,11 +1714,13 @@
   GtkLabel *self = GTK_LABEL (widget);
   gboolean select_on_focus;
   GtkWidget *prev_focus;
+  gboolean prev_focus_was_child;
 
   if (self->select_info == NULL)
     return FALSE;
 
   prev_focus = gtk_root_get_focus (gtk_widget_get_root (widget));
+  prev_focus_was_child = prev_focus && gtk_widget_is_ancestor (prev_focus, widget);
 
   if (!GTK_WIDGET_CLASS (gtk_label_parent_class)->grab_focus (widget))
     return FALSE;
@@ -1730,14 +1732,12 @@
                     &select_on_focus,
                     NULL);
 
-      if (select_on_focus && !self->in_click &&
-          !(prev_focus && gtk_widget_is_ancestor (prev_focus, widget)))
+      if (select_on_focus && !self->in_click && !prev_focus_was_child)
         gtk_label_select_region (self, 0, -1);
     }
   else
     {
-      if (self->select_info->links && !self->in_click &&
-          !(prev_focus && gtk_widget_is_ancestor (prev_focus, widget)))
+      if (self->select_info->links && !self->in_click && !prev_focus_was_child)
         {
           guint i;
 
PATCH

# SplashOS: a menu with sections that is opened right after it was made (the
# right-click menus of most apps) was measured before the lines between its
# sections were added: it came out too low and scrolled. The lines are added
# before the menu is shown now.
patch -p1 <<'PATCH'
--- a/gtk/gtkmenusectionbox.c
+++ b/gtk/gtkmenusectionbox.c
@@ -180,6 +180,21 @@
     }
 }
 
+/* Adds the separators that are still to come. A menu that is shown right
+ * after it was made would be measured without them otherwise.
+ */
+void
+gtk_menu_section_box_flush_separators (GtkMenuSectionBox *box)
+{
+  box = box->toplevel;
+
+  if (box->separator_sync_idle)
+    {
+      g_source_remove (box->separator_sync_idle);
+      gtk_menu_section_box_handle_sync_separators (box);
+    }
+}
+
 static void
 gtk_popover_item_activate (GtkWidget *button,
                            gpointer   user_data)
--- a/gtk/gtkmenusectionboxprivate.h
+++ b/gtk/gtkmenusectionboxprivate.h
@@ -51,5 +51,7 @@
 gboolean                gtk_menu_section_box_remove_custom              (GtkPopoverMenu *popover,
                                                                          GtkWidget      *child);
 
+void                    gtk_menu_section_box_flush_separators           (GtkMenuSectionBox   *box);
+
 G_END_DECLS
 
--- a/gtk/gtkpopovermenu.c
+++ b/gtk/gtkpopovermenu.c
@@ -572,8 +572,19 @@
 static void
 gtk_popover_menu_show (GtkWidget *widget)
 {
+  GtkWidget *child;
+
   gtk_popover_menu_set_open_submenu (GTK_POPOVER_MENU (widget), NULL);
 
+  /* The size is decided now: the separators have to be there */
+  for (child = gtk_widget_get_first_child (gtk_popover_menu_get_stack (GTK_POPOVER_MENU (widget)));
+       child != NULL;
+       child = gtk_widget_get_next_sibling (child))
+    {
+      if (GTK_IS_MENU_SECTION_BOX (child))
+        gtk_menu_section_box_flush_separators (GTK_MENU_SECTION_BOX (child));
+    }
+
   GTK_WIDGET_CLASS (gtk_popover_menu_parent_class)->show (widget);
 }
 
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

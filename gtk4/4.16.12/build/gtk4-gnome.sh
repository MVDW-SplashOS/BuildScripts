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

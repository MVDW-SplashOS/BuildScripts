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

# rclone - servers and cloud storage as folders, for Files (splash_files).
# The official static binary: a build would need Go, which nothing else in
# SplashOS does. It mounts through fusermount3 (fuse3).
install -v -D -m755 rclone /usr/bin/rclone
install -v -D -m644 rclone.1 /usr/share/man/man1/rclone.1

/usr/bin/rclone version

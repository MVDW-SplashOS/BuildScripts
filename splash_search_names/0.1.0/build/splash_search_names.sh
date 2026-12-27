# splash-search's models that name what is in pictures and films: RAM++ for
# photos, PixAI Tagger for drawings and who is in them (both Apache-2.0).
# Without them splash-search works, and pictures have no tags.
install -v -d -m755 /usr/share/splash-search
install -v -m644 models/*.onnx /usr/share/splash-search/

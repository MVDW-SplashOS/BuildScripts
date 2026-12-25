pip3 wheel -w dist --no-build-isolation --no-deps $PWD

pip3 install --no-index --only-binary :all: --no-user --find-links dist Markupsafe

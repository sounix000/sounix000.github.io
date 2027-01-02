# Build and check the site, then commit everything and push.
# Stops if the build or any check fails.
set -e
make check
git add .
git commit -m "Updates"
git push origin main

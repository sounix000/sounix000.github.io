# Build the site, then commit everything and push. Stops if the build fails.
set -e
make
git add .
git commit -m "Updates"
git push origin main

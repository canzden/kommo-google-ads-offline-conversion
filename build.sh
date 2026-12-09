
#!/usr/bin/env bash
set -euo pipefail

# config
PY_VERSION="3.12"
ARCH="x86_64"
IMAGE="public.ecr.aws/lambda/python:${PY_VERSION}-${ARCH}"

BUILD_DIR="package"
ZIP_NAME="package.zip"

# pre-cleanup and creating package dir
rm -rf "$BUILD_DIR" "$ZIP_NAME"
mkdir -p "$BUILD_DIR"

# install dependencies using lambda runtime
echo "Pulling $IMAGE and python deps …"
uv export --locked --no-default-groups --no-emit-project --format requirements.txt |
docker run --rm -i \
  --platform "linux/${ARCH}" \
  --entrypoint /bin/bash \
  -v "$PWD":/var/task \
  -w /var/task \
  "$IMAGE" -c "
    set -euo pipefail
    cat > /tmp/requirements.txt
    pip install --require-hashes --no-deps --no-cache-dir \
        -r /tmp/requirements.txt \
        -t ${BUILD_DIR}
  "

# package application as it is specified in aws docs
echo "Packaging the app source code as flat dir structure inside package"
(cd package && zip -qr ../package.zip . -x '*.pyc')
zip -q package.zip google-ads-credentials.json
(cd app/aws-lambda && zip -q ../../package.zip lambda_function.py)
(cd app && zip -qr ../package.zip . -x 'aws-lambda/*' '*.pyc')
rm -rf "$BUILD_DIR"

echo "Created $ZIP_NAME"

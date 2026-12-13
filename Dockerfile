ARG BASE_IMAGE=prefecthq/prefect:3-python3.12
FROM ${BASE_IMAGE}
ARG TY_VERSION=1.4.0
ARG RUFF_VERSION=0.17.7
ARG PYRIGHT_VERSION=1.1.414
ARG IMPORT_LINTER_VERSION=2.17
ARG DEPTRY_VERSION=0.25.1
ARG VULTURE_VERSION=2.16
ARG MUTMUT_VERSION=3.10.0
ARG PYTEST_VERSION=9.2.0
ARG HYPOTHESIS_VERSION=6.173.2
ENV DEBIAN_FRONTEND=noninteractive
RUN apt-get update \
 && apt-get install -y --no-install-recommends git ca-certificates nodejs npm \
 && rm -rf /var/lib/apt/lists/*
RUN pip install --no-cache-dir \
     "ty==${TY_VERSION}" \
     "ruff==${RUFF_VERSION}" \
     "import-linter==${IMPORT_LINTER_VERSION}" \
     "deptry==${DEPTRY_VERSION}" \
     "vulture==${VULTURE_VERSION}" \
     "mutmut==${MUTMUT_VERSION}" \
     "pytest==${PYTEST_VERSION}" \
     "hypothesis==${HYPOTHESIS_VERSION}"
RUN npm install -g "pyright@${PYRIGHT_VERSION}"
COPY gates.sh /opt/check/gates.sh
RUN chmod +x /opt/check/gates.sh
ENV PYTHONUNBUFFERED=1

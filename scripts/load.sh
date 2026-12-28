#!/usr/bin/env bash
cd "$(dirname "$0")/.."
kubectl run k6 --rm -i --restart=Never --image=grafana/k6 -- run - < load/test.js

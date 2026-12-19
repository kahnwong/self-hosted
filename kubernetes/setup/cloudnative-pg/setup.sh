#!/bin/bash

kubectl apply --server-side -f \
	https://raw.githubusercontent.com/cloudnative-pg/cloudnative-pg/release-1.31/releases/cnpg-1.31.0.yaml

#!/bin/bash

if curl -fsS --max-time 5 https://example.com -o /dev/null; then
    echo "Network is working"
else
    echo "Network connectivity failed"
    exit 1
fi

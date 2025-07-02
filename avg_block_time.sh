#!/bin/bash

N_SAMPLE="${N_SAMPLE:-10}"
NETWORK="${NETWORK:-"devnet"}"
RPC="https://${NETWORK}.rpc.agoric.net/block"
echo "Collecting $N_SAMPLE block timestamps to calculate average block time..."

prev_height=0
prev_time=0
total_delta=0
count=0

while [ $count -lt $N_SAMPLE ]; do
    resp=$(curl -s $RPC)
    height=$(echo "$resp" | jq -r '.result.block.header.height')
    time=$(echo "$resp" | jq -r '.result.block.header.time' | sed 's/Z//')

    epoch_time=$(date -j -f "%Y-%m-%dT%H:%M:%S" "$time" +"%s" 2>/dev/null)

    if [ "$prev_height" -ne 0 ] && [ "$epoch_time" != "" ]; then
        delta=$((epoch_time - prev_time))
        if [ "$delta" -gt 0 ]; then
            total_delta=$((total_delta + delta))
            count=$((count + 1))
        fi
    fi

    prev_height=$height
    prev_time=$epoch_time
    sleep 5
done

avg_time=$(echo "scale=2; $total_delta / $count" | bc)
echo "✅ Average block time for $NETWORK over $count blocks: $avg_time seconds"

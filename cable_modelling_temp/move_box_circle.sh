#!/bin/bash

RADIUS=2.0
Z=1.0
SPEED=5.0 #0.5  # radians per second
RATE=100 #10    # Hz
DT=$(echo "1.0 / $RATE" | bc -l)

echo "Moving 'box' in a circle with radius $RADIUS at z=$Z..."

t=0.0
while true; do
    X=$(echo "$RADIUS * c($SPEED * $t)" | bc -l)
    Y=$(echo "$RADIUS * s($SPEED * $t)" | bc -l)

    gz service -s /world/empty/set_pose_vector \
      --reqtype gz.msgs.Pose_V \
      --reptype gz.msgs.Boolean \
      --timeout 1000 \
      --req "pose { name: \"box\" position { x: $X y: $Y z: $Z } orientation { x: 0 y: 0 z: 0 w: 1 } }" > /dev/null

    t=$(echo "$t + $DT" | bc -l)
    sleep $DT
done

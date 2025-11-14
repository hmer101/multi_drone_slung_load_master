#!/usr/bin/env python3

import math
import time
import gz.transport13 as gz_transport #13
from gz.transport13 import Node
from gz.msgs10.pose_v_pb2 import Pose_V
from gz.msgs10.boolean_pb2 import Boolean

#import gz.msgs10 as gz_msgs
#from gz.msgs10.pose_pb2 import Pose
# import gz.transport13 as gz_transport
# import gz.msgs10.pose_pb2 as pose_pb2
# import gz.msgs10.pose_v_pb2 as pose_v_pb2  # If this fails, we’ll build it manually

# Initialize Gazebo Transport
node = Node()
#pub = node.Publisher("/world/empty/set_pose_vector", Pose_V) #gz_msgs.pose_v_pb2.Pose_V) #gz_msgs.pose_v_pb2.Pose_V
#pub = node.advertise("/world/empty/set_pose_vector", Pose_V)


#client = node.service_client("/world/empty/set_pose_vector")
# client = gz_transport.ServiceClient()
# service_name = "/world/empty/set_pose_vector"
# request_type = Pose_V


time.sleep(1.0)  # Let publisher initialize

# Circle parameters
radius = 2.0        # meters
z_height = 1.0      # fixed height
speed = 0.5         # angular speed (rad/s)
update_rate = 100    # Hz
dt = 1.0 / update_rate

print("Moving 'box' in a circle... Press Ctrl+C to stop.")

try:
    t = 0.0
    while True:
        x = radius * math.cos(speed * t)
        y = radius * math.sin(speed * t)
        z = z_height

        pose_msg = Pose_V() #gz.msgs.Pose_V()
        pose = pose_msg.pose.add()
        pose.name = "box"
        pose.position.x = x
        pose.position.y = y
        pose.position.z = z

        # Identity quaternion (no rotation)
        pose.orientation.w = 1.0

        #pub.publish(pose_msg)

        # Send the request using Node.request
        result, response = node.request(
            service="/world/empty/set_pose_vector",
            request=pose_msg,
            request_type=Pose_V,
            response_type=Boolean,
            timeout=1000  # ms
        )

        if not result:
            print("Service request failed.")

        t += dt
        time.sleep(dt)

except KeyboardInterrupt:
    print("\nStopped.")

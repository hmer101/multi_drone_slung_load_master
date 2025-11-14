#!/bin/bash

# Function to deliniate setup stages
print_stage() {
  echo -e "\n\033[1;34m=====================\033[0m"
  echo -e "\033[1;34m$1\033[0m"
  echo -e "\033[1;34m=====================\033[0m"
}

##############
### Git submodules ###
##############
print_stage "Stage 1: Git setup"
cd /multi_drone_slung_load_master

# Set all Git modules as safe
#git config --global --unset-all safe.directory 
#git submodule foreach 'git config --global --add safe.directory $(pwd)'

git config --global --add safe.directory '*'

# Make sure all submodules are at the version specified in the master GitHub (should be if cloned with: git clone https://github.com/hmer101/multi_drone_slung_load_master.git --recurse-submodules)
# git submodule foreach 'git stash' # To stash changes for each submodule before switching

git submodule update --init --recursive

# Check that each submodule is of the expected commit (look at folders in GitHub online for e.g. 'name@3ft48d' to see expected commit) 
# git submodule status


##############
### UPDATE PX4 MSGS TO MATCH ###
##############
# Copy of px4_msgs
# rm -f /multi_drone_slung_load_master/ws_ros2/src/px4_msgs/msg/*.msg
# rm -f /multi_drone_slung_load_master/ws_ros2/src/px4_msgs/srv/*.srv
# cp /multi_drone_slung_load_master/repos/PX4-Autopilot/msg/*.msg /multi_drone_slung_load_master/ws_ros2/src/px4_msgs/msg/
# cp /multi_drone_slung_load_master/repos/PX4-Autopilot/msg/versioned/*.msg /multi_drone_slung_load_master/ws_ros2/src/px4_msgs/msg/
# cp /multi_drone_slung_load_master/repos/PX4-Autopilot/srv/*.srv /multi_drone_slung_load_master/ws_ros2/src/px4_msgs/srv/


##############
### PX4 1 ###
##############
print_stage "Stage 2: PX4 setup script"

bash /multi_drone_slung_load_master/repos/PX4-Autopilot/Tools/setup/ubuntu.sh


##############
### BUILD ROS2 WORKSPACE ###
##############
print_stage "Stage 3: ROS2 workspace setup"

# Build first part of workspace (ensures that a funcitoning colcon workspace is created before making frame transforms)
cd /multi_drone_slung_load_master/ws_ros2/
colcon build --packages-select  px4_msgs

# Make the frame_transforms.so
cd /multi_drone_slung_load_master/ws_ros2/src/multi_drone_slung_load/multi_drone_slung_load/frame_transforms && \
. /opt/ros/humble/setup.sh && \
mkdir -p build && \
cd build && \
cmake .. && \
make && \
cp _frame_transforms.cpython-310-x86_64-linux-gnu.so ../../_frame_transforms.so

# Get dependencies for gz_bridge
cd /multi_drone_slung_load_master/ws_ros2/
rosdep install -r --from-paths src -i -y --rosdistro humble

# Build second part of workspace
colcon build --packages-skip px4_msgs

# Make the cyclonedds.xml file readable by all users (required for ROS2 to read it)
chmod 644 /multi_drone_slung_load_master/cyclonedds.xml

# Manually enable multicast on the loopback interface (required for ROS2 to work with CycloneDDS)
# ifconfig lo multicast
# route add -net 224.0.0.0 netmask 240.0.0.0 dev lo

#ip l set lo multicast on # Run this if a ros node says "failed to run multicast on lo" or similar


##############
### PYTHON ###
##############
print_stage "Stage 4: Python setup"

# Install Python dependencies (note this has to happen here rather than in the Dockerfile as the above setup add required python package sources)
pip install -r /multi_drone_slung_load_master/requirements.txt

# Fix rqt_graph (attempted, not fied properly yet)
# apt update
# apt install graphviz
# pip install pyparsing==2.4.7

# Fix xacro
pip3 uninstall xacro -y
apt update
apt install --reinstall ros-humble-xacro

##############
### Micro-XRCE-DDS-Agent ###
##############
print_stage "Stage 5: Micro-XRCE-DDS-Agent setup"

cd /multi_drone_slung_load_master/repos/Micro-XRCE-DDS-Agent
mkdir build
cd build
cmake ..
make
make install #sudo
ldconfig /usr/local/lib/ #sudo


##############
### Simulation ###
##############
# Install additional dependencies for Gazebo PX4 SITL simulation
apt-get update && apt-get install -y \
    python3-gz-transport13 \
    && rm -rf /var/lib/apt/lists/*

##############
### PX4 2 ###
##############
print_stage "Stage 6: PX4 build" # NOTE: Not yet tested having this after the Micro-XRCE-DDS-Agent build

cd /multi_drone_slung_load_master/repos/PX4-Autopilot/
print_stage "Stage 4: PX4 setup"

make px4_sitl gz_x500 # simulation

# make px4_fmu-v6x_default # Hardware


# NOTE: Sometimes have to run this script twice to properly set up

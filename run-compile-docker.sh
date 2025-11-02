#!/bin/bash
IMAGE_NAME=ubuntu:14.04-251102
CONTAINER_NAME=ubuntu-1404


if docker ps -a | grep ${CONTAINER_NAME} > /dev/null;then
    echo "start container: ${CONTAINER_NAME}!"
    docker start -ai  ${CONTAINER_NAME}
else
    echo "Pull image and create container !"
    # docker pull ubuntu:14.04
    docker run -it --name ${CONTAINER_NAME} -v ${PWD}/:/src ${IMAGE_NAME} /bin/bash
    exit

    ###################################################################
    # 第一次进入container后，执行下面脚本    
    ###################################################################

    # 安装软件 
    apt-get update && apt-get install -y build-essential libncurses5-dev automake pkg-config libevent-dev 

    ###### 1. build kernel ######
    cd src
    if [ ! -e linux-2.6.26.tar.xz ]; then
        wget https://mirrors.edge.kernel.org/pub/linux/kernel/v2.6/linux-2.6.26.tar.xz
    fi
    if [ ! -d linux-2.6.26 ]; then
        tar xf linux-2.6.26.tar.xz
        patch -p0 < patch-2.6.26
    fi
    cd linux-2.6.26
    make ARM=i386 defconfig
    make menuconfig # 保存退出
    make bzImage -j8

    ###### 2. build busybox ######
    cd ..
    if [ ! -e busybox-1.30.1.tar.bz2 ]; then
        wget https://busybox.net/downloads/busybox-1.30.1.tar.bz2
    fi
    if [ ! -d busybox-1.30.1 ]; then
        tar -xjf busybox-1.30.1.tar.bz2
    fi
    cd busybox-1.30.1
    make defconfig

    # Settings -> Build static binary（no share libs）-> Press 'y'
    # Shells -> Job control -> Press 'n'
    make menuconfig 
    make -j8 && make install

    ###### 2. build rootfs ######
    # 创建镜像
    cd ..
    dd if=/dev/zero of=initrd.img count=1024 bs=4096
    mkfs.ext2 initrd.img

    mkdir rootfs
    sudo mount -o loop initrd.img rootfs
    sudo mkdir rootfs/dev
    sudo mknod rootfs/dev/console c 5 1
    sudo mknod rootfs/dev/null c 1 3
    sudo mknod rootfs/dev/ram b 1 0
    sudo cp -r busybox-1.30.1/_install/* rootfs
    sudo umount rootfs

fi



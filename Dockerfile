# Dockerfile (CPU 버전, Ubuntu 기반)
FROM ubuntu:20.04

ENV DEBIAN_FRONTEND=noninteractive

# 기본 패키지 설치
RUN apt-get update && apt-get install -y \
    git build-essential cmake wget libopencv-dev pkg-config \
    ca-certificates && \
    rm -rf /var/lib/apt/lists/*

WORKDIR /opt

# darknet 소스 클론 (pjreddie repo)
RUN git clone https://github.com/pjreddie/darknet.git && \
    cd darknet && \
    # Makefile 수정: GPU=0 CUDNN=0 OPENCV=1 (기본은 Makefile에 따라 다름)
    sed -i 's/GPU=1/GPU=0/' darknet/Makefile || true && \
    sed -i 's/CUDNN=1/CUDNN=0/' darknet/Makefile || true && \
    sed -i 's/OPENCV=0/OPENCV=1/' darknet/Makefile || true

WORKDIR /opt/darknet

# 빌드
RUN make

# 실행 스크립트 복사
COPY run.sh /usr/local/bin/run-yolo
RUN chmod +x /usr/local/bin/run-yolo

# 작업 디렉토리
WORKDIR /data

# 기본 커맨드: url을 인수로 받는 run-yolo 스크립트
ENTRYPOINT ["run-yolo"]



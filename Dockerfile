FROM nvidia/cuda:12.1.0-devel-ubuntu22.04

# Set CUDA environment
ENV PATH="/usr/local/cuda/bin:${PATH}"
ENV LD_LIBRARY_PATH="/usr/local/cuda/lib64:${LD_LIBRARY_PATH}"

# Install dependencies
RUN apt-get update && apt-get install -y \
    build-essential \
    cmake \
    git \
    libcurl4-openssl-dev \
    && rm -rf /var/lib/apt/lists/*

# Download and extract llama.cpp
RUN apt-get update && apt-get install -y wget unzip && \
    export http_proxy="" && export https_proxy="" && \
    wget -O llama.cpp.zip https://github.com/ggerganov/llama.cpp/archive/refs/heads/master.zip && \
    unzip llama.cpp.zip && \
    mv llama.cpp-master /llama.cpp && \
    rm llama.cpp.zip && \
    apt-get remove -y wget unzip && \
    apt-get autoremove -y && \
    rm -rf /var/lib/apt/lists/*

# Build llama.cpp with CUDA support
WORKDIR /llama.cpp
RUN cmake -B build -DGGML_CUDA=ON -DBUILD_SHARED_LIBS=OFF
RUN cmake --build build --config Release -j --clean-first --target llama-server

# Copy binary to /usr/local/bin
RUN cp build/bin/llama-server /usr/local/bin/

# Set working directory
WORKDIR /

# Default command
CMD ["llama-server"]
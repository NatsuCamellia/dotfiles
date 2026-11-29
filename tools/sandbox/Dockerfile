FROM ubuntu:26.04

ENV DEBIAN_FRONTEND=noninteractive LANG=C.UTF-8

RUN apt-get update && apt-get install -y --no-install-recommends \
    build-essential ca-certificates curl wget git jq ripgrep fd-find unzip \
    iputils-ping poppler-utils fonts-noto-cjk
RUN ln -s /usr/bin/fdfind /usr/local/bin/fd
RUN rm -rf /var/lib/apt/lists

# replace user ubuntu with agent
RUN userdel -r ubuntu
RUN useradd -m -s /bin/bash agent
# RUN echo 'agent ALL=(ALL) NOPASSWD:ALL' > /etc/sudoers.d/agent

USER agent
ENV PATH=/home/agent/.local/bin:$PATH
RUN curl -fsSL https://claude.ai/install.sh | bash
RUN mkdir -p /home/agent/.claude

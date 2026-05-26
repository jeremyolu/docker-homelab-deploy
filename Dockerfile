FROM jenkins/jenkins:lts
USER root
RUN apt-get update && \
    apt-get install -y wget libicu-dev && \
    wget https://dot.net/v1/dotnet-install.sh -O dotnet-install.sh && \
    chmod +x dotnet-install.sh && \
    ./dotnet-install.sh --channel 9.0 --install-dir /usr/local/bin && \
    rm dotnet-install.sh
ENV PATH="$PATH:/usr/local/bin"
USER jenkins
FROM jenkins/jenkins:lts-jdk21

# Docker CLI only (the engine is the Codespace's, reached through the mounted socket)
COPY --from=docker:cli /usr/local/bin/docker /usr/local/bin/docker

# Plugins the CI and CD pipelines need, installed at image build time
COPY plugins.txt /usr/share/jenkins/ref/plugins.txt
RUN jenkins-plugin-cli --plugin-file /usr/share/jenkins/ref/plugins.txt

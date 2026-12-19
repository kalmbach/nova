FROM ubuntu:26.04

WORKDIR /home/ubuntu

COPY nova.sh nova.sh
RUN chmod +x nova.sh

RUN apt-get update && apt-get install -y sudo 
RUN usermod -aG sudo ubuntu && echo '%sudo ALL=(ALL) NOPASSWD:ALL' >> /etc/sudoers

USER ubuntu
ENTRYPOINT ["./nova.sh"]

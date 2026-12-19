all: run

run: build
	clear && docker run --cap-add=NET_ADMIN -it --rm nova

build:
	docker build -t nova .

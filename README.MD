# torproxy docker image
Uses:
- https://api.github.com/repos/ValdikSS/tor-relay-scanner to get obsf4 bridges
- privoxy
- tor

## build:
~~~
docker build --tag zamal/torproxy:test .
~~~

## run:
Start docker container and use it's 3128 port as HTTP proxy.
~~~
docker run -it -d \
    --name torproxy \
    -p 3128:3128 \
    -v /root/torproxy.app:/app \
    --cap-drop=ALL --security-opt=no-new-privileges --read-only -u 65534 \
    --tmpfs /tmp \
    zamal/torproxy
~~~


## usage example:
~~~
    curl --proxy "http://localhost:3128" "https://ident.me"
~~~

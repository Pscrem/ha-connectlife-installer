FROM alpine:3.20
RUN apk add --no-cache curl unzip ca-certificates
COPY run.sh /run.sh
RUN chmod a+x /run.sh
CMD ["/run.sh"]

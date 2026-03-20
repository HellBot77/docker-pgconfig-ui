FROM alpine/git AS base

ARG TAG=latest
RUN git clone https://github.com/pgconfig/ui.git && \
    cd ui && \
    ([[ "$TAG" = "latest" ]] || git checkout ${TAG}) && \
    rm -rf .git && \
    PATCH="\
    let baseURL = 'https://api.pgconfig.org/v1/tuning/';\n\
    try {\n\
        const request = new XMLHttpRequest();\n\
        request.open('GET', '/base.txt', false);\n\
        request.send();\n\
        if (request.status === 200) { baseURL = request.responseText; }\n\
    } catch (e) { console.error(e); }\
    " && \
    sed -i "/const instance/i$PATCH" src/http/index.js && \
    sed -i "/baseURL:/c\baseURL: baseURL," src/http/index.js

FROM --platform=$BUILDPLATFORM node:22-alpine AS build

WORKDIR /ui
COPY --from=base /git/ui .
RUN yarn --frozen-lockfile && \
    yarn build

FROM joseluisq/static-web-server

COPY --from=build /ui/dist ./public

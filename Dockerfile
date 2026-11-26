# Raumplaner platform as one container for Render (or any host that runs a Dockerfile).
# Apache + PHP, because the package was built for exactly that: site/.htaccess carries the security
# headers and the blocked paths, and site/api/*.php are the three small server files.
# Nothing is built here. site/ is the finished package from tools/make_dist.py.
#
# RENDER UPLOAD: docker/ and site/ arrive packed in raumplaner-site.tar.gz, or split into the parts
# raumplaner-site.tar.gz.part-aa, -ab, ... (never both), because GitHub's web upload takes no folders
# and no dot files such as site/.htaccess. The archive holds the same files byte for byte.
FROM php:8.3-apache

# Production PHP settings (no error text in answers), the Apache modules .htaccess needs,
# and the stock site switched off in favour of ours.
RUN mv "$PHP_INI_DIR/php.ini-production" "$PHP_INI_DIR/php.ini" \
 && a2enmod rewrite headers deflate filter \
 && a2dissite 000-default \
 && mkdir -p /opt/health && printf 'ok\n' > /opt/health/ok.txt

COPY raumplaner-site.tar.gz* /tmp/pkg/
# sed: a checkout on Windows may have turned the line ends into CRLF, which a shell script does not survive.
RUN cat /tmp/pkg/raumplaner-site.tar.gz* | tar -xzf - --no-same-owner -C /tmp/pkg \
 && cp /tmp/pkg/docker/site.conf /etc/apache2/sites-available/planner.conf \
 && cp /tmp/pkg/docker/start.sh /usr/local/bin/planner-start \
 && sed -i 's/\r$//' /usr/local/bin/planner-start /etc/apache2/sites-available/planner.conf \
 && chmod 755 /usr/local/bin/planner-start && a2ensite planner \
 && cp -a /tmp/pkg/site/. /var/www/html/ \
 && rm -rf /tmp/pkg

# Render sets PORT itself (10000 unless changed in the dashboard). The value here is for a run elsewhere.
ENV PORT=10000
EXPOSE 10000

CMD ["planner-start"]

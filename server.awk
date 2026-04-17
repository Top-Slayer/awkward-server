gawk '
BEGIN {
    port = 8080
    server = "/inet/tcp/" port "/0/0"

    print "AWK login server running on port", port

    while (1) {
        if ((server |& getline req) > 0) {

            print "Request:", req > "/dev/stderr"

            # Only handle GET line
            split(req, r, " ")

            method = r[1]
            path = r[2]

            if (method != "GET") {
                send(server, "405 Method Not Allowed", "Only GET supported")
                continue
            }

            # parse /login?user=...&pass=...
            if (path ~ /^\/login\?/) {
                n = split(path, tmp, "[?&=]")

                user = tmp[3]
                pass = tmp[5]

                if (auth(user, pass)) {
                    send(server, "200 OK", "LOGIN SUCCESS")
                } else {
                    send(server, "401 Unauthorized", "LOGIN FAILED")
                }
            } else {
                send(server, "404 Not Found", "UNKNOWN ROUTE")
            }

            close(server)
        }
    }
}

# -------------------------
function auth(u, p) {
    file = "users.txt"

    while ((getline line < file) > 0) {
        split(line, a, ":")
        if (a[1] == u && a[2] == p)
            return 1
    }
    close(file)
    return 0
}

# -------------------------
function send(s, status, body) {
    print "HTTP/1.1 " status "\r\n" \
          "Content-Type: text/plain\r\n" \
          "Content-Length: " length(body) "\r\n" \
          "\r\n" \
          body |& s
}
'

"""Oyunu ev agina https ile acar. Yalniz web/ klasoru, yalniz verilen ag adresi. Kullanim: telefon_sunucu.py <ip> <kapi> <web> <sertifika> <anahtar>"""
import sys, ssl, functools
from http.server import ThreadingHTTPServer, SimpleHTTPRequestHandler
ip, kapi, web, ser, an = sys.argv[1:]
class I(SimpleHTTPRequestHandler):
    timeout = 60
    def list_directory(self, path): self.send_error(404)
    def end_headers(self): self.send_header("Cache-Control", "no-cache"); super().end_headers()
    def log_message(self, *a): pass
c = ssl.SSLContext(ssl.PROTOCOL_TLS_SERVER); c.load_cert_chain(ser, an)
s = ThreadingHTTPServer((ip, int(kapi)), functools.partial(I, directory=web))
s.socket = c.wrap_socket(s.socket, server_side=True, do_handshake_on_connect=False)
s.serve_forever()

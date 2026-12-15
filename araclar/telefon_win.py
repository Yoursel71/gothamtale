"""Yeni surumu Tailscale ile telefona acar (yalniz kendi tailnet'in gorur, internete acik degil). Pencere kapaninca durur."""
import os, json, subprocess, functools, threading
from http.server import ThreadingHTTPServer, SimpleHTTPRequestHandler
K = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..')
class I(SimpleHTTPRequestHandler):
    timeout = 60
    def list_directory(self, path): self.send_error(404)
    def end_headers(self): self.send_header('Cache-Control', 'no-cache'); super().end_headers()
    def log_message(self, *a): pass
s = ThreadingHTTPServer(('127.0.0.1', 8767), functools.partial(I, directory=os.path.join(K, 'web')))
threading.Thread(target=s.serve_forever, daemon=True).start()
ad = json.loads(subprocess.run(['tailscale', 'status', '--json'], capture_output=True, check=True).stdout)['Self']['DNSName'].rstrip('.')
u = f'https://{ad}/'
try:
    import qrcode; q = qrcode.QRCode(border=2); q.add_data(u); q.print_ascii(invert=True)
except Exception: pass
print('\n  Open on your phone (Tailscale must be ON):', u, '\n  Keep this window open. Close it to stop.\n', flush=True)
subprocess.run(['tailscale', 'serve', 'http://127.0.0.1:8767'])      # on planda: kapaninca paylasim da biter

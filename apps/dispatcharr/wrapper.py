from dispatcharr.asgi import application as django_asgi
from starlette.applications import Starlette
from starlette.routing import Mount, Route
from starlette.staticfiles import StaticFiles
from starlette.responses import RedirectResponse

routes = [
  Mount("/static", app=StaticFiles(directory="/app/static"), name="static"),
  Mount("/assets", app=StaticFiles(directory="/app/static/assets"), name="assets"),
  Mount("/logos",  app=StaticFiles(directory="/data/logos"), name="logos"),
  Route("/admin", lambda req: RedirectResponse(url="/login", status_code=301)),
  Mount("/", app=django_asgi)
]

app = Starlette(routes=routes)
application = app

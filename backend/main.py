# main.py - the starting point of our élan backend

# Import the FastAPI class from the fastapi package we installed
from fastapi import FastAPI

# CORSMiddleware decides which websites are allowed to call our backend
from fastapi.middleware.cors import CORSMiddleware

# Import the Supabase connection we created in supabase_client.py
from supabase_client import supabase

# Import the group of authentication routes we wrote in auth.py
from auth import router as auth_router

# Create our app. Every feature we build later (register, login, wardrobe...)
# will be attached to this "app" object.
app = FastAPI(title="élan Backend")

# CORS: the browser blocks a web page from calling a server at a different
# address, unless that server allows it. While we develop, we allow pages
# running on localhost or 127.0.0.1 (any port), which is where Flutter Web runs.
app.add_middleware(
    CORSMiddleware,
    allow_origin_regex=r"http://(localhost|127\.0\.0\.1)(:\d+)?",
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# Plug the authentication routes into our app.
# After this line, /auth/register exists.
app.include_router(auth_router)


# This line means: when someone opens the main address ("/")
# using a GET request, run the function written just below it.
@app.get("/")
def home():
    # Whatever we return is turned into JSON (a simple text data format)
    # and sent back to whoever asked.
    return {"message": "Welcome to the élan backend"}


# A test route: it checks that our backend can really talk to Supabase
@app.get("/supabase-test")
def supabase_test():
    # "try" means: attempt this, and if something goes wrong, jump to "except"
    try:
        # Ask Supabase Auth for the list of registered users.
        # This only works if our URL and secret key are correct.
        users = supabase.auth.admin.list_users()

        # No users exist yet, so we expect the count to be 0
        return {"status": "connected", "users_found": len(users)}

    except Exception as error:
        # If anything failed, send back the error text so we can read it
        return {"status": "failed", "error": str(error)}


# This block runs ONLY when we press the Run button (or type "python main.py").
# It does not run when uvicorn imports this file from the command line.
if __name__ == "__main__":
    # Import uvicorn, the server that runs our FastAPI app
    import uvicorn

    # Start the server: run our "app" on this computer (127.0.0.1) at port 8000
    uvicorn.run(app, host="127.0.0.1", port=8000)
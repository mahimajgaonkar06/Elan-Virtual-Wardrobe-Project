# supabase_client.py - creates the connection between our backend and Supabase

# "os" is a built-in Python tool that lets us read values from the computer's environment
import os

# load_dotenv reads our .env file and loads its values so Python can use them
from dotenv import load_dotenv

# create_client builds the connection, and Client is just the "type" of that connection
from supabase import create_client, Client

# Step 1: read the .env file (this finds SUPABASE_URL and SUPABASE_KEY)
load_dotenv()

# Step 2: pick the two values out, using the names we wrote in .env
SUPABASE_URL = os.getenv("SUPABASE_URL")
SUPABASE_KEY = os.getenv("SUPABASE_KEY")

# Step 3: safety check - if either value is missing, stop with a clear message
# instead of a confusing error later
if not SUPABASE_URL or not SUPABASE_KEY:
    raise ValueError("SUPABASE_URL or SUPABASE_KEY is missing in the .env file")

# Step 4: create the shared connection. Any other file can import "supabase"
# from here and use it to talk to our Supabase project.
supabase: Client = create_client(SUPABASE_URL, SUPABASE_KEY)


# A function that builds a brand-new connection every time it is called.
# We use it for register and login, so one user's session never gets
# mixed into our shared "supabase" connection above.
def new_supabase_client() -> Client:
    return create_client(SUPABASE_URL, SUPABASE_KEY)
def get_user_supabase_client(access_token: str) -> Client:
    """
    Creates a Supabase client for the currently logged-in user.
    Uses the publishable key and user's access token.
    """

    publishable_key = os.getenv("SUPABASE_PUBLISHABLE_KEY")

    if not publishable_key:
        raise ValueError("SUPABASE_PUBLISHABLE_KEY is missing in .env")

    client = create_client(SUPABASE_URL, publishable_key)

    client.postgrest.auth(access_token)

    return client
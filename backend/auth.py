# auth.py - everything about registering, logging in, logging out
# and resetting passwords

# APIRouter lets us keep these routes in their own file.
# HTTPException lets us send a clear error message back to the user.
# Depends lets one function use another function (we use it for the token check).
from fastapi import APIRouter, HTTPException, Depends

# HTTPBearer reads the "Authorization: Bearer <token>" header for us.
# It also adds an "Authorize" button to the /docs page so we can test.
from fastapi.security import HTTPBearer, HTTPAuthorizationCredentials

# BaseModel lets us describe what data we expect to receive
from pydantic import BaseModel

# The helper we added: a fresh Supabase connection for each register/login
from supabase_client import new_supabase_client

# A router is a small group of routes. Every route here starts with /auth
router = APIRouter(prefix="/auth", tags=["Authentication"])

# This object looks for the token in the request header
bearer_scheme = HTTPBearer()


# ---------------------------------------------------------------
# SHARED HELPER: the password rules
# ---------------------------------------------------------------

# We write the password rules ONCE here, and both register and reset-password
# use this function. If a rule changes later, we change it in one place only.
def check_password_rules(password: str, confirm_password: str):
    # Rule 1: at least 8 characters long
    if len(password) < 8:
        raise HTTPException(status_code=400, detail="Password must be at least 8 characters")

    # Rule 2: at least one letter and at least one number
    has_letter = any(character.isalpha() for character in password)
    has_number = any(character.isdigit() for character in password)
    if not has_letter or not has_number:
        raise HTTPException(status_code=400, detail="Password must contain a letter and a number")

    # Rule 3: the two passwords must match (the "confirm password" box)
    if password != confirm_password:
        raise HTTPException(status_code=400, detail="Passwords do not match")


# ---------------------------------------------------------------
# REGISTER
# ---------------------------------------------------------------

# This class describes the data the register endpoint expects to receive.
# FastAPI checks automatically that all three fields are present and are text.
class RegisterRequest(BaseModel):
    email: str
    password: str
    confirm_password: str


# POST means "the user is sending us data". The full address is /auth/register
@router.post("/register")
def register(data: RegisterRequest):
    # Clean the email: remove spaces at the ends and make it lowercase
    email = data.email.strip().lower()

    # Check 1: the email must look like an email
    if "@" not in email or "." not in email:
        raise HTTPException(status_code=400, detail="Please enter a valid email address")

    # Check 2: the password rules (length, letter and number, match)
    check_password_rules(data.password, data.confirm_password)

    # All checks passed, so ask Supabase Auth to create the user
    try:
        client = new_supabase_client()
        result = client.auth.sign_up({"email": email, "password": data.password})
    except Exception as error:
        # Supabase refused (for example, this email is already registered)
        raise HTTPException(status_code=400, detail=str(error))

    # Safety check: Supabase should have returned the new user
    if result.user is None:
        raise HTTPException(status_code=400, detail="Could not create the account")

    # Success: send back a message and the new user's id and email
    return {
        "message": "Account created successfully",
        "user_id": result.user.id,
        "email": result.user.email,
    }


# ---------------------------------------------------------------
# LOGIN
# ---------------------------------------------------------------

# The data the login endpoint expects: just an email and a password
class LoginRequest(BaseModel):
    email: str
    password: str


# The full address is /auth/login
@router.post("/login")
def login(data: LoginRequest):
    # Clean the email the same way as in register
    email = data.email.strip().lower()

    # Ask Supabase Auth to check the email and password
    try:
        client = new_supabase_client()
        result = client.auth.sign_in_with_password(
            {"email": email, "password": data.password}
        )
    except Exception:
        # We give one general message on purpose. We do not say whether the
        # email or the password was wrong, so nobody can use our app to find
        # out which emails are registered.
        raise HTTPException(status_code=401, detail="Incorrect email or password")

    # Safety check: a successful login must come with a session (the tokens)
    if result.session is None:
        raise HTTPException(status_code=401, detail="Incorrect email or password")

    # Success: send back the tokens. Flutter will keep them and send the
    # access token with every later request to prove who the user is.
    return {
        "message": "Login successful",
        "access_token": result.session.access_token,
        "refresh_token": result.session.refresh_token,
        "user_id": result.user.id,
        "email": result.user.email,
    }


# ---------------------------------------------------------------
# PROTECTED ROUTES: the token check
# ---------------------------------------------------------------

# This function is our "security guard". Any route that lists it with Depends(...)
# will only run if the request carries a valid access token.
def get_current_user(credentials: HTTPAuthorizationCredentials = Depends(bearer_scheme)):
    # Pull the token text out of the "Authorization: Bearer <token>" header
    token = credentials.credentials

    # Ask Supabase: "is this token valid, and who does it belong to?"
    try:
        client = new_supabase_client()
        result = client.auth.get_user(token)
    except Exception:
        raise HTTPException(status_code=401, detail="Invalid or expired token")

    # Safety check: a valid token must give us a user
    if result is None or result.user is None:
        raise HTTPException(status_code=401, detail="Invalid or expired token")

    # Hand the user and the token to the route that asked for the guard
    return {"user": result.user, "token": token}


# A protected test route: it only works with a valid token.
# The full address is /auth/me (GET means "give me something")
@router.get("/me")
def who_am_i(current=Depends(get_current_user)):
    return {
        "user_id": current["user"].id,
        "email": current["user"].email,
    }


# ---------------------------------------------------------------
# LOGOUT
# ---------------------------------------------------------------

# The full address is /auth/logout. It is protected, so only a logged-in user
# can use it, and it ends that user's session in Supabase.
@router.post("/logout")
def logout(current=Depends(get_current_user)):
    try:
        client = new_supabase_client()
        # Tell Supabase Auth to end the session that belongs to this token
        client.auth.admin.sign_out(current["token"])
    except Exception:
        raise HTTPException(status_code=400, detail="Could not log out")

    return {"message": "Logged out successfully"}


# ---------------------------------------------------------------
# FORGOT PASSWORD (step 1: ask for the reset email)
# ---------------------------------------------------------------

# The only thing we need from the user here is their email
class ForgotPasswordRequest(BaseModel):
    email: str


# The full address is /auth/forgot-password
@router.post("/forgot-password")
def forgot_password(data: ForgotPasswordRequest):
    email = data.email.strip().lower()

    try:
        client = new_supabase_client()
        # Ask Supabase to email a reset link to this address
        client.auth.reset_password_for_email(email)
    except Exception as error:
        # We hide the problem from the user, but print it in OUR terminal
        # so that we can see what went wrong while we are building.
        print("forgot-password problem:", error)

    # Always the same reply, whether the email exists or not
    return {"message": "If this email is registered, a reset link has been sent"}


# ---------------------------------------------------------------
# RESET PASSWORD (step 2: set the new password)
# ---------------------------------------------------------------

# What we need: the temporary token from the email link, and the new password twice
class ResetPasswordRequest(BaseModel):
    access_token: str
    new_password: str
    confirm_password: str


# The full address is /auth/reset-password
@router.post("/reset-password")
def reset_password(data: ResetPasswordRequest):
    # Apply the same password rules as register
    check_password_rules(data.new_password, data.confirm_password)

    # Ask Supabase who this reset token belongs to (this also proves it is valid)
    try:
        client = new_supabase_client()
        result = client.auth.get_user(data.access_token)
    except Exception:
        raise HTTPException(status_code=401, detail="Invalid or expired reset link")

    if result is None or result.user is None:
        raise HTTPException(status_code=401, detail="Invalid or expired reset link")

    # The token is valid, so change this user's password with our admin power
    try:
        client.auth.admin.update_user_by_id(
            result.user.id, {"password": data.new_password}
        )
    except Exception as error:
        raise HTTPException(status_code=400, detail=str(error))

    return {"message": "Password changed successfully"}
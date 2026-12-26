# profile.py - handles user profile operations

from fastapi import APIRouter, Depends, HTTPException
from pydantic import BaseModel
from typing import Optional

from auth import get_current_user
from supabase_client import get_user_supabase_client

# Create a separate router for profile APIs
router = APIRouter(
    prefix="/profile",
    tags=["Profile"]
)
class ProfileData(BaseModel):
    gender: Optional[str] = None
    height: Optional[float] = None
    weight: Optional[float] = None
    waist: Optional[float] = None
    bust: Optional[float] = None
    shoulder: Optional[float] = None
    hip: Optional[float] = None
    body_shape: Optional[str] = None
    photo_url: Optional[str] = None
@router.get("/me")
def get_my_profile(current_user: dict = Depends(get_current_user)):

    # Get the logged-in user's ID
    user_id = current_user["user"].id

    # Create a Supabase connection using this user's access token
    client = get_user_supabase_client(current_user["token"])

    try:
        # Fetch only this user's profile
        result = (
            client.table("profiles")
            .select("*")
            .eq("user_id", user_id)
            .limit(1)
            .execute()
        )

        # Check whether a profile exists
        if not result.data:
            return {
                "success": True,
                "message": "Profile not found",
                "profile": None
            }

        return {
            "success": True,
            "profile": result.data[0]
        }

    except Exception as e:
        raise HTTPException(
            status_code=500,
            detail=f"Could not fetch profile: {str(e)}"
        )

@router.post("/save")
def save_profile(
    profile: ProfileData,
    current_user: dict = Depends(get_current_user)
):
    # Get the logged-in user's ID
    user_id = current_user["user"].id

    # Connect using the user's access token
    client = get_user_supabase_client(current_user["token"])

    try:
        # Convert profile information into a dictionary
        profile_data = profile.model_dump(exclude_unset=True)

        # Attach the logged-in user's ID
        profile_data["user_id"] = user_id

        # Save the profile in Supabase
        result = (
            client.table("profiles")
            .upsert(profile_data, on_conflict="user_id")
            .execute()
        )

        return {
            "success": True,
            "message": "Profile saved successfully",
            "profile": result.data[0] if result.data else None
        }

    except Exception as e:
        raise HTTPException(
            status_code=500,
            detail=f"Could not save profile: {str(e)}"
        )
@router.put("/update")
def update_profile(
    profile: ProfileData,
    current_user: dict = Depends(get_current_user)
):
    # Get the logged-in user's ID
    user_id = current_user["user"].id

    # Connect using the user's access token
    client = get_user_supabase_client(current_user["token"])

    try:
        # Get only the fields sent by Flutter
        profile_data = profile.model_dump(exclude_unset=True)

        if not profile_data:
            raise HTTPException(
                status_code=400,
                detail="No profile information provided"
            )

        # Update only the logged-in user's profile
        result = (
            client.table("profiles")
            .update(profile_data)
            .eq("user_id", user_id)
            .execute()
        )

        if not result.data:
            raise HTTPException(
                status_code=404,
                detail="Profile not found"
            )

        return {
            "success": True,
            "message": "Profile updated successfully",
            "profile": result.data[0]
        }

    except HTTPException:
        raise

    except Exception as e:
        raise HTTPException(
            status_code=500,
            detail=f"Could not update profile: {str(e)}"
        )
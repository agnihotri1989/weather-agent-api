from fastapi import FastAPI
import httpx


app = FastAPI()


async def get_weather(city: str):
    url = f"https://wttr.in/{city}?format=j1"
    async with httpx.AsyncClient() as client:
        response = await client.get(url)
        deta = response.json()
    current = data["current_condition"][0]
    return {
        "city": city,
        "temp_c": current["temp_C"],
        "condition": current["weatherDesc"][0]["value"],
    }


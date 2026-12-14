"""Weather from Environment and Climate Change Canada (ECCC).

Little Elephant serves Canada, so this plugin reads the official MSC GeoMet
city-page forecasts (https://api.weather.gc.ca, no API key, Open Government
Licence - Canada; attribution: "Source: Environment and Climate Change
Canada"). It replaces the upstream QWeather plugin, and it never looks up the
caller's IP address: the location is what the user says, else the agent's
configured default_location.
"""
import httpx
from config.logger import setup_logging
from plugins_func.register import register_function, ToolType, ActionResponse, Action
from typing import TYPE_CHECKING

if TYPE_CHECKING:
    from core.connection import ConnectionHandler

TAG = __name__
logger = setup_logging()

ECCC_ITEMS = "https://api.weather.gc.ca/collections/citypageweather-realtime/items"
ATTRIBUTION = "数据来源：加拿大环境与气候变化部 (Environment and Climate Change Canada)"

GET_WEATHER_FUNCTION_DESC = {
    "type": "function",
    "function": {
        "name": "get_weather",
        "description": (
            "查询加拿大城市的天气（数据来自加拿大环境与气候变化部）。"
            "location 用城市的英文名，例如 Vancouver、Richmond、Burnaby、Toronto；"
            "用户没说城市时不要传 location，使用设备默认城市。"
            "重要：本地天气已在上下文中提供，用户未指明其他城市时不要调用此工具。"
            "只支持加拿大城市。"
        ),
        "parameters": {
            "type": "object",
            "properties": {
                "location": {
                    "type": "string",
                    "description": "加拿大城市英文名，例如 Vancouver。可选",
                },
                "lang": {
                    "type": "string",
                    "description": "用户语言code，例如zh_CN/en_US，默认zh_CN",
                },
            },
            "required": ["lang"],
        },
    },
}

# Common Chinese names for Canadian cities -> ECCC English names.
CITY_ALIASES = {
    "温哥华": "Vancouver", "溫哥華": "Vancouver", "列治文": "Richmond", "里士满": "Richmond",
    "本拿比": "Burnaby", "素里": "Surrey", "萨里": "Surrey", "高贵林": "Coquitlam",
    "北温": "North Vancouver", "西温": "West Vancouver", "维多利亚": "Victoria",
    "基洛纳": "Kelowna", "多伦多": "Toronto", "多倫多": "Toronto", "蒙特利尔": "Montréal",
    "满地可": "Montréal", "渥太华": "Ottawa", "卡尔加里": "Calgary", "埃德蒙顿": "Edmonton",
    "温尼伯": "Winnipeg", "哈利法克斯": "Halifax", "魁北克": "Québec", "萨斯卡通": "Saskatoon",
    "里贾纳": "Regina", "密西沙加": "Mississauga", "万锦": "Markham", "列治文山": "Richmond Hill",
}


def _en(x):
    """ECCC fields are {"en": ..., "fr": ...}; values may nest under "value"."""
    if isinstance(x, dict):
        if "value" in x:
            return _en(x["value"])
        return x.get("en")
    return x


async def _find_city(client: httpx.AsyncClient, name: str):
    r = await client.get(ECCC_ITEMS, params={"f": "json", "q": name, "limit": 50})
    r.raise_for_status()
    feats = r.json().get("features", [])
    if not feats:
        return None
    want = name.casefold()
    exact = [f for f in feats if (_en(f["properties"].get("name")) or "").casefold() == want]
    pick = (exact or feats)[0]
    # Prefer British Columbia when several provinces share a city name.
    for f in exact:
        if str(f["properties"].get("identifier", "")).startswith("bc-"):
            pick = f
            break
    return pick["properties"]


def _build_report(p: dict) -> str:
    name = _en(p.get("name"))
    cc = p.get("currentConditions") or {}
    lines = [f"位置：{name}, Canada"]
    cond = _en(cc.get("condition"))
    temp = _en(cc.get("temperature"))
    hum = _en(cc.get("relativeHumidity"))
    wind = cc.get("wind") or {}
    now = "当前：" + ", ".join(
        s for s in (
            cond,
            f"{temp}°C" if temp is not None else None,
            f"湿度 {hum}%" if hum is not None else None,
            f"风速 {_en(wind.get('speed'))} km/h" if wind.get("speed") else None,
        ) if s
    )
    lines.append(now)
    warnings = p.get("warnings") or []
    for w in warnings[:2]:
        desc = _en(w.get("description")) if isinstance(w, dict) else None
        if desc:
            lines.append(f"天气警报：{desc}")
    forecasts = (p.get("forecastGroup") or {}).get("forecasts") or []
    if forecasts:
        lines.append("预报（英文原文，请用用户的语言转述）：")
        for f in forecasts[:6]:
            period = _en((f.get("period") or {}).get("textForecastName"))
            text = _en(f.get("textSummary"))
            if period and text:
                lines.append(f"  {period}: {text}")
    lines.append(ATTRIBUTION)
    return "\n".join(lines)


@register_function("get_weather", GET_WEATHER_FUNCTION_DESC, ToolType.SYSTEM_CTL)
async def get_weather(conn: "ConnectionHandler", location: str = None, lang: str = "zh_CN"):
    from core.utils.cache.manager import cache_manager, CacheType

    weather_config = conn.config.get("plugins", {}).get("get_weather", {})
    location = (location or "").strip() or weather_config.get("default_location") or "Vancouver"
    location = CITY_ALIASES.get(location, location)

    cache_key = f"eccc_weather_{location.casefold()}"
    cached = cache_manager.get(CacheType.WEATHER, cache_key)
    if cached:
        return ActionResponse(Action.REQLLM, cached, None)

    try:
        async with httpx.AsyncClient(timeout=10.0) as client:
            props = await _find_city(client, location)
    except Exception as e:
        logger.bind(tag=TAG).error(f"ECCC weather request failed for {location}: {e}")
        return ActionResponse(Action.REQLLM, "加拿大气象局的天气服务暂时连不上，请稍后再试", None)

    if not props:
        return ActionResponse(
            Action.REQLLM,
            f"在加拿大气象局的数据里找不到 {location}。目前只支持加拿大城市的天气",
            None,
        )
    report = _build_report(props)
    cache_manager.set(CacheType.WEATHER, cache_key, report)
    return ActionResponse(Action.REQLLM, report, None)

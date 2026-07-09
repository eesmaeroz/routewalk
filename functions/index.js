const functions = require("firebase-functions");
const https = require("https");

exports.generateStory = functions.https.onCall(async (data, context) => {
  // Auth kontrolü
  if (!context.auth) {
    throw new functions.https.HttpsError("unauthenticated", "Giriş gerekli");
  }

  const { placeName, lat, lon } = data;

  // Overpass API ile yakın tarihi yer bul
  let finalPlaceName = placeName || "Bu bölge";

  if (lat && lon && !placeName) {
    try {
      const overpassQuery = `[out:json];node(around:500,${lat},${lon})["historic"];out 1;`;
      const overpassData = await makeRequest(
        "overpass-api.de",
        "/api/interpreter",
        "POST",
        `data=${encodeURIComponent(overpassQuery)}`,
      );
      const parsed = JSON.parse(overpassData);
      if (parsed.elements && parsed.elements.length > 0) {
        const tags = parsed.elements[0].tags;
        finalPlaceName = tags["name:tr"] || tags["name"] || "Bu tarihi yer";
      }
    } catch (e) {
      console.log("Overpass hatası:", e);
    }
  }

  // Claude API ile hikaye üret
  const claudeApiKey = functions.config().claude.api_key;

  const body = JSON.stringify({
    model: "claude-haiku-4-5-20251001",
    max_tokens: 150,
    messages: [{
      role: "user",
      content: `${finalPlaceName} hakkında yürüyüşçüler için 2-3 cümlelik ilginç ve kısa bir hikaye yaz. Türkçe yaz, sade ve akıcı olsun.`,
    }],
  });

  const claudeData = await makeRequest(
    "api.anthropic.com",
    "/v1/messages",
    "POST",
    body,
    {
      "Content-Type": "application/json",
      "x-api-key": claudeApiKey,
      "anthropic-version": "2023-06-01",
    },
  );

  const parsed = JSON.parse(claudeData);
  return {
    place: finalPlaceName,
    story: parsed.content[0].text,
  };
});

function makeRequest(hostname, path, method, body, headers = {}) {
  return new Promise((resolve, reject) => {
    const defaultHeaders = {
      "Content-Type": "application/x-www-form-urlencoded",
      "Content-Length": Buffer.byteLength(body),
      ...headers,
    };

    if (headers["Content-Type"]) {
      defaultHeaders["Content-Length"] = Buffer.byteLength(body);
    }

    const options = {
      hostname,
      path,
      method,
      headers: defaultHeaders,
    };

    const req = https.request(options, (res) => {
      let data = "";
      res.on("data", (chunk) => { data += chunk; });
      res.on("end", () => resolve(data));
    });

    req.on("error", reject);
    req.write(body);
    req.end();
  });
}
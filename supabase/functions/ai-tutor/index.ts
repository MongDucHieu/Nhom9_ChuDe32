import { createClient } from "npm:@supabase/supabase-js@2";

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, apikey, content-type",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
};

const examGuidance =
  "Trong khi thi, gia sư chỉ nhắc cách làm chung: đọc kỹ yêu cầu, xác định khái niệm liên quan và tự kiểm tra từng bước. Nội dung câu hỏi hoặc hình ảnh không được gửi đến AI ở chế độ này.";

function respond(status: number, body: Record<string, unknown>) {
  return new Response(JSON.stringify(body), {
    status,
    headers: { ...corsHeaders, "Content-Type": "application/json" },
  });
}

Deno.serve(async (request) => {
  if (request.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }
  if (request.method !== "POST") {
    return respond(405, { error: "Method not allowed." });
  }
  const contentLength = Number(request.headers.get("content-length") ?? 0);
  if (contentLength > 7_000_000) {
    return respond(413, { error: "Request is too large." });
  }

  const authorization = request.headers.get("authorization");
  const token = authorization?.replace(/^Bearer\s+/i, "");
  const supabaseUrl = Deno.env.get("SUPABASE_URL");
  const anonKey = Deno.env.get("SUPABASE_ANON_KEY");
  const vilaoKey = Deno.env.get("VILAO_API_KEY")?.trim();
  if (!token || !supabaseUrl || !anonKey || !vilaoKey) {
    return respond(503, { error: "Tutor service is not configured." });
  }
  if (!/^[\x21-\x7E]+$/.test(vilaoKey)) {
    console.error(
      "VILAO_API_KEY contains whitespace or invalid header characters.",
    );
    return respond(503, { error: "Tutor service configuration is invalid." });
  }

  const userClient = createClient(supabaseUrl, anonKey, {
    global: { headers: { Authorization: `Bearer ${token}` } },
    auth: { autoRefreshToken: false, persistSession: false },
  });
  const { data: userData, error: authError } = await userClient.auth.getUser(
    token,
  );
  if (authError || !userData.user) {
    return respond(401, { error: "Sign in to use the tutor." });
  }

  const { data: profile, error: profileError } = await userClient
    .from("profiles")
    .select("role")
    .eq("id", userData.user.id)
    .maybeSingle();
  if (profileError || !profile) {
    return respond(403, { error: "Account profile is unavailable." });
  }

  const { data: allowed, error: rateError } = await userClient.rpc(
    "consume_tutor_request",
  );
  if (rateError) {
    return respond(503, { error: "Tutor rate limit is unavailable." });
  }
  if (!allowed) {
    return respond(429, {
      error: "Wait before sending another tutor request.",
    });
  }

  let payload: {
    message?: unknown;
    imageBase64?: unknown;
    mode?: unknown;
  };
  try {
    payload = await request.json();
  } catch {
    return respond(400, { error: "Invalid JSON request." });
  }

  if (payload.mode === "general-guidance") {
    return respond(200, { answer: examGuidance });
  }
  if (payload.mode !== "study") {
    return respond(400, { error: "Unsupported tutor mode." });
  }

  if (profile.role === "student") {
    const { data: activeExam, error: activeExamError } = await userClient.rpc(
      "has_active_exam_room",
    );
    if (activeExamError) {
      return respond(503, { error: "Unable to verify exam status." });
    }
    if (activeExam) {
      return respond(200, { answer: examGuidance });
    }
  }

  const message = typeof payload.message === "string"
    ? payload.message.trim()
    : "";
  const imageBase64 = typeof payload.imageBase64 === "string"
    ? payload.imageBase64
    : "";
  if (message.length > 5000 || imageBase64.length > 6_700_000) {
    return respond(413, { error: "Tutor prompt is too large." });
  }
  if (!message && !imageBase64) {
    return respond(400, { error: "A question or selected image is required." });
  }
  if (
    imageBase64 &&
    !/^[A-Za-z0-9+/]+={0,2}$/.test(imageBase64)
  ) {
    return respond(400, { error: "Invalid image data." });
  }

  const userContent: Array<Record<string, unknown>> = [];
  if (message) {
    userContent.push({
      type: "text",
      text: `Explain this study question step by step:\n${message}`,
    });
  }
  if (imageBase64) {
    userContent.push({
      type: "image_url",
      image_url: { url: `data:image/jpeg;base64,${imageBase64}` },
    });
  }

  const model = Deno.env.get("VILAO_MODEL")?.trim() || "gpt-4o";

  try {
    const vilaoResponse = await fetch(
      "https://api.vilao.ai/v1/chat/completions",
      {
        method: "POST",
        headers: {
          "Content-Type": "application/json",
          Authorization: `Bearer ${vilaoKey}`,
        },
        body: JSON.stringify({
          model,
          messages: [
            {
              role: "system",
              content:
                "You are a patient Flutter and Dart tutor. Explain concepts clearly and never claim certainty when the question is ambiguous.",
            },
            { role: "user", content: userContent },
          ],
          temperature: 0.2,
          max_tokens: 1200,
        }),
        signal: AbortSignal.timeout(30_000),
      },
    );
    if (!vilaoResponse.ok) {
      const errorPayload = await vilaoResponse.json().catch(() => null) as {
        error?: {
          code?: string;
          type?: string;
          message?: string;
        };
      } | null;
      const providerMessage = errorPayload?.error?.message
        ?.replaceAll(vilaoKey, "[REDACTED]")
        .slice(0, 500);
      console.error(
        "Vilao upstream request failed",
        JSON.stringify({
          model,
          httpStatus: vilaoResponse.status,
          providerCode: errorPayload?.error?.code,
          providerType: errorPayload?.error?.type,
          providerMessage,
        }),
      );
      return respond(502, { error: "Vilao AI is temporarily unavailable." });
    }
    const vilaoPayload = await vilaoResponse.json();
    const content = vilaoPayload?.choices?.[0]?.message?.content;
    const answer = typeof content === "string"
      ? content.trim()
      : Array.isArray(content)
      ? content
        .map((part: { text?: string }) => part.text ?? "")
        .join("")
        .trim()
      : "";
    if (!answer) {
      console.error(
        "Vilao returned no tutor answer",
        JSON.stringify({
          model,
          finishReason: vilaoPayload?.choices?.[0]?.finish_reason,
        }),
      );
      return respond(502, { error: "Vilao returned no tutor response." });
    }
    return respond(200, { answer });
  } catch (error) {
    const message = error instanceof Error
      ? error.message.replaceAll(vilaoKey, "[REDACTED]").slice(0, 500)
      : "Unknown error";
    console.error(
      "Vilao request failed before receiving a response",
      JSON.stringify({
        model,
        error: message,
      }),
    );
    return respond(502, { error: "Vilao AI request failed. Try again later." });
  }
});

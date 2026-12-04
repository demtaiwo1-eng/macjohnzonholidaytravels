import { createClient } from "npm:@supabase/supabase-js@2";

const cors = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
};

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: cors });
  if (req.method !== "POST") return Response.json({ error: "Method not allowed" }, { status: 405, headers: cors });

  try {
    const body = await req.json();
    const departureCity = String(body.departureCity ?? "").trim().slice(0, 100);
    const destination = String(body.destination ?? "").trim().slice(0, 100);
    const departureDate = String(body.departureDate ?? "");
    const adults = Number(body.adults ?? 2);
    const children = Number(body.children ?? 0);
    const minNights = Number(body.minNights ?? 1);
    const maxNights = Number(body.maxNights ?? 30);
    if (!departureCity || !/^\d{4}-\d{2}-\d{2}$/.test(departureDate)) {
      return Response.json({ error: "Departure city and a valid departure date are required." }, { status: 400, headers: cors });
    }
    if (!Number.isInteger(adults) || adults < 1 || adults > 12 || !Number.isInteger(children) || children < 0 || children > 10 || !Number.isInteger(minNights) || !Number.isInteger(maxNights) || minNights < 1 || maxNights > 60 || minNights > maxNights) {
      return Response.json({ error: "Traveller count or trip duration is invalid." }, { status: 400, headers: cors });
    }
    const date = new Date(departureDate + "T00:00:00.000Z");
    if (Number.isNaN(date.valueOf()) || date.toISOString().slice(0,10) !== departureDate || date < new Date(new Date().toISOString().slice(0,10) + "T00:00:00.000Z")) {
      return Response.json({ error: "Departure date must be today or in the future." }, { status: 400, headers: cors });
    }
    const supabaseUrl = Deno.env.get("SUPABASE_URL");
    const anonKey = Deno.env.get("SUPABASE_ANON_KEY");
    if (!supabaseUrl || !anonKey) return Response.json({ error: "Search service is not configured." }, { status: 503, headers: cors });
    const supabase = createClient(supabaseUrl, anonKey, { auth: { persistSession: false } });

    let query = supabase.from("package_offers").select(
      "id,departure_city,departure_airport_code,departure_date,return_date,nights,adults,children,board_basis,inclusions,exclusions,price_minor,currency,availability_count,price_checked_at,valid_until,hotel:hotels!inner(id,slug,name,star_rating,guest_rating,review_count,facilities,hero_image_url,destination:destinations!inner(id,slug,name,country))"
    ).eq("status", "published")
      .ilike("departure_city", departureCity)
      .gte("departure_date", departureDate)
      .gte("nights", minNights).lte("nights", maxNights)
      .eq("adults", adults).eq("children", children)
      .eq("hotel.published", true).eq("hotel.destination.published", true)
      .order("price_minor", { ascending: true }).limit(100);

    const { data, error } = await query;
    if (error) throw error;
    const filtered = (data ?? []).filter((offer) => {
      const destinationName = offer.hotel?.destination?.name ?? "";
      return !destination || destinationName.toLowerCase().includes(destination.toLowerCase());
    });
    return Response.json({
      results: filtered,
      count: filtered.length,
      source: "macjohnzon-published-inventory",
      disclaimer: "Supplier rates and availability must be revalidated before booking."
    }, { headers: { ...cors, "Cache-Control": "no-store" } });
  } catch (error) {
    console.error("holiday-search error", error);
    return Response.json({ error: "Unable to search holidays right now." }, { status: 500, headers: cors });
  }
});

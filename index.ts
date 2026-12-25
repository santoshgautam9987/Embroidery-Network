
import { serve } from "https://deno.land/std@0.224.0/http/server.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2";
serve(async (req) => {
 if(req.method!=="POST") return new Response("Method not allowed",{status:405});
 const supabase=createClient(Deno.env.get("SUPABASE_URL")!,Deno.env.get("SUPABASE_ANON_KEY")!,{global:{headers:{Authorization:req.headers.get("Authorization")||""}}});
 const {data:{user}}=await supabase.auth.getUser();
 if(!user) return Response.json({error:"Login required"},{status:401});
 const {data:p}=await supabase.from("profiles").select("role").eq("id",user.id).single();
 if(!p || !["worker","employer"].includes(p.role)) return Response.json({error:"Profile missing"},{status:400});
 const amount=p.role==="worker"?2500:10000;
 const key=Deno.env.get("RAZORPAY_KEY_ID")!,secret=Deno.env.get("RAZORPAY_KEY_SECRET")!;
 const response=await fetch("https://api.razorpay.com/v1/orders",{method:"POST",headers:{Authorization:"Basic "+btoa(key+":"+secret),"Content-Type":"application/json"},body:JSON.stringify({amount,currency:"INR",receipt:"en_"+user.id.slice(0,8)+"_"+Date.now(),notes:{user_id:user.id,role:p.role}})});
 const order=await response.json();
 if(!response.ok) return Response.json({error:"Order creation failed"},{status:502});
 await supabase.from("payments").insert({user_id:user.id,gateway_order_id:order.id,amount_paise:amount,status:"created"});
 return Response.json({key,order_id:order.id,amount,currency:"INR"});
});

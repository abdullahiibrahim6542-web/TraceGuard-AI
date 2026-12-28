import { redirect } from "next/navigation";
import { createClient } from "@/lib/supabase/server";
import Dashboard from "@/components/Dashboard";

export default async function Page(){
 const sb=await createClient(); const {data:{user}}=await sb.auth.getUser(); if(!user) redirect("/login");
 const {data:profile}=await sb.from("profiles").select("role,display_name").eq("id",user.id).maybeSingle();
 const {data:devices}=await sb.from("devices").select("id,name,platform,status,last_seen_at").order("created_at",{ascending:false});
 return <Dashboard email={user.email??""} role={profile?.role??"user"} devices={devices??[]}/>;
}
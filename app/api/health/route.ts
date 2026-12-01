import {getPortfolio} from "@/lib/portfolio-server";
export const dynamic="force-dynamic";
export async function GET(){const data=await getPortfolio();const connected=data.storage==="supabase";return Response.json({status:connected?"ok":"degraded",storage:data.storage,version:2,dataModel:"atelier_sd",projectCount:data.projects.length},{status:connected?200:503,headers:{"Cache-Control":"no-store"}})}

-- Renforcement (conseils de sécurité Supabase) : les fonctions de déclencheur
-- ne sont pas appelables par l'API, et touch_updated_at a un search_path fixe.

alter function public.touch_updated_at() set search_path = '';

revoke execute on function public.handle_new_user() from public, anon, authenticated;
revoke execute on function public.notify_list_status() from public, anon, authenticated;
revoke execute on function public.notify_substitution() from public, anon, authenticated;
revoke execute on function public.substitution_defaults() from public, anon, authenticated;
revoke execute on function public.list_items_keep_latest() from public, anon, authenticated;
revoke execute on function public.touch_updated_at() from public, anon, authenticated;

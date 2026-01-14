import { createClient } from '@supabase/supabase-js'

const supabaseUrl = import.meta.env.VITE_SUPABASE_URL
const supabaseAnonKey = import.meta.env.VITE_SUPABASE_ANON_KEY

if (!supabaseUrl || !supabaseAnonKey) {
  throw new Error('Missing Supabase environment variables. Please check your .env file.')
}

// Validate URL format
if (supabaseUrl.includes('supabase.com/dashboard')) {
  throw new Error(
    'Invalid Supabase URL format. ' +
    'The URL should be: https://[your-project-ref].supabase.co\n' +
    'NOT: https://supabase.com/dashboard/project/...\n' +
    'Get the correct URL from: Settings > API > Project URL'
  )
}

if (!supabaseUrl.includes('.supabase.co')) {
  console.warn('Warning: Supabase URL does not match expected format (should end with .supabase.co)')
}

export const supabase = createClient(supabaseUrl, supabaseAnonKey)


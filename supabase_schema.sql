-- ============================================================================
-- MealMate - Supabase Database Schema
-- Smart Meal Planner & Nutrition Tracking App
-- ============================================================================

-- Enable UUID extension
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- ============================================================================
-- 1. USERS TABLE
-- Stores user profile information linked to Supabase Auth
-- ============================================================================
CREATE TABLE public.users (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    email TEXT NOT NULL UNIQUE,
    display_name TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Enable RLS for users
ALTER TABLE public.users ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Users can view their own profile"
    ON public.users FOR SELECT
    USING (auth.uid() = id);

CREATE POLICY "Users can update their own profile"
    ON public.users FOR UPDATE
    USING (auth.uid() = id);

CREATE POLICY "Users can insert their own profile"
    ON public.users FOR INSERT
    WITH CHECK (auth.uid() = id);

-- ============================================================================
-- 2. DAILY_GOALS TABLE
-- Stores daily calorie and macronutrient targets per user per date
-- ============================================================================
CREATE TABLE public.daily_goals (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL REFERENCES public.users(id) ON DELETE CASCADE,
    date DATE NOT NULL,
    target_calories DOUBLE PRECISION NOT NULL DEFAULT 2000,
    target_protein DOUBLE PRECISION NOT NULL DEFAULT 50,
    target_carbs DOUBLE PRECISION NOT NULL DEFAULT 250,
    target_fats DOUBLE PRECISION NOT NULL DEFAULT 65,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    UNIQUE(user_id, date)
);

-- Enable RLS for daily_goals
ALTER TABLE public.daily_goals ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Users can manage their own goals"
    ON public.daily_goals FOR ALL
    USING (auth.uid() = user_id);

-- ============================================================================
-- 3. FOOD_ITEMS TABLE (Dictionary)
-- Master list of food items with default nutritional values per serving
-- ============================================================================
CREATE TABLE public.food_items (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    name TEXT NOT NULL,
    default_calories DOUBLE PRECISION NOT NULL DEFAULT 0,
    default_protein DOUBLE PRECISION NOT NULL DEFAULT 0,
    default_carbs DOUBLE PRECISION NOT NULL DEFAULT 0,
    default_fats DOUBLE PRECISION NOT NULL DEFAULT 0,
    category TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Enable RLS for food_items (readable by all authenticated users)
ALTER TABLE public.food_items ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Authenticated users can read food items"
    ON public.food_items FOR SELECT
    TO authenticated
    USING (true);

CREATE POLICY "Authenticated users can insert food items"
    ON public.food_items FOR INSERT
    TO authenticated
    WITH CHECK (true);

-- ============================================================================
-- 4. MEAL_ENTRIES TABLE
-- Logs individual food consumption entries per user per date/meal type
-- ============================================================================
CREATE TABLE public.meal_entries (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL REFERENCES public.users(id) ON DELETE CASCADE,
    date DATE NOT NULL,
    meal_type TEXT NOT NULL CHECK (meal_type IN ('Breakfast', 'Lunch', 'Dinner', 'Snack')),
    food_item_id UUID REFERENCES public.food_items(id) ON DELETE SET NULL,
    custom_name TEXT,
    quantity DOUBLE PRECISION NOT NULL DEFAULT 1 CHECK (quantity > 0),
    total_calories DOUBLE PRECISION NOT NULL DEFAULT 0,
    total_protein DOUBLE PRECISION NOT NULL DEFAULT 0,
    total_carbs DOUBLE PRECISION NOT NULL DEFAULT 0,
    total_fats DOUBLE PRECISION NOT NULL DEFAULT 0,
    sync_status BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Enable RLS for meal_entries
ALTER TABLE public.meal_entries ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Users can manage their own meal entries"
    ON public.meal_entries FOR ALL
    USING (auth.uid() = user_id);

-- ============================================================================
-- INDEXES for performance
-- ============================================================================
CREATE INDEX idx_daily_goals_user_date ON public.daily_goals(user_id, date);
CREATE INDEX idx_meal_entries_user_date ON public.meal_entries(user_id, date);
CREATE INDEX idx_meal_entries_sync ON public.meal_entries(sync_status) WHERE sync_status = FALSE;
CREATE INDEX idx_food_items_name ON public.food_items(name);

-- ============================================================================
-- SEED DATA: Common food items
-- ============================================================================
INSERT INTO public.food_items (name, default_calories, default_protein, default_carbs, default_fats, category) VALUES
('Chicken Breast (100g)', 165, 31, 0, 3.6, 'Protein'),
('Brown Rice (1 cup)', 216, 5, 45, 1.8, 'Grains'),
('Salmon Fillet (100g)', 208, 20, 0, 13, 'Protein'),
('Banana', 105, 1.3, 27, 0.4, 'Fruits'),
('Apple', 95, 0.5, 25, 0.3, 'Fruits'),
('Egg (1 large)', 78, 6, 0.6, 5, 'Protein'),
('Greek Yogurt (1 cup)', 130, 12, 9, 4.5, 'Dairy'),
('Whole Wheat Bread (1 slice)', 81, 4, 14, 1.1, 'Grains'),
('Avocado (1 medium)', 240, 3, 12, 22, 'Fruits'),
('Broccoli (1 cup)', 55, 3.7, 11, 0.6, 'Vegetables'),
('Oatmeal (1 cup)', 154, 5, 27, 2.6, 'Grains'),
('Almonds (1 oz)', 164, 6, 6, 14, 'Nuts'),
('Sweet Potato (1 medium)', 103, 2.3, 24, 0.1, 'Vegetables'),
('Cottage Cheese (1 cup)', 206, 28, 6, 9, 'Dairy'),
('Spinach (1 cup raw)', 7, 0.9, 1.1, 0.1, 'Vegetables'),
('Milk (1 cup)', 149, 8, 12, 8, 'Dairy'),
('Turkey Breast (100g)', 135, 30, 0, 1, 'Protein'),
('Pasta (1 cup cooked)', 220, 8, 43, 1.3, 'Grains'),
('Orange', 62, 1.2, 15, 0.2, 'Fruits'),
('Peanut Butter (2 tbsp)', 188, 8, 6, 16, 'Nuts'),
('Lentils (1 cup cooked)', 230, 18, 40, 0.8, 'Legumes'),
('Grilled Paneer (100g)', 265, 18, 1.2, 20, 'Dairy'),
('White Rice (1 cup)', 206, 4.3, 45, 0.4, 'Grains'),
('Chapati (1 medium)', 120, 3.5, 20, 3, 'Grains'),
('Dal Fry (1 cup)', 150, 9, 20, 4, 'Legumes'),
('Mixed Vegetable Curry (1 cup)', 130, 4, 18, 5, 'Vegetables'),
('Protein Shake (1 scoop)', 120, 24, 3, 1, 'Supplements'),
('Coffee with Milk', 50, 2, 5, 2, 'Beverages'),
('Green Tea', 2, 0, 0, 0, 'Beverages'),
('Smoothie Bowl', 280, 8, 45, 8, 'Beverages');

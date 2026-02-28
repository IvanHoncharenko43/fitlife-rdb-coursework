--
-- PostgreSQL database dump
--

-- Dumped from database version 17.6
-- Dumped by pg_dump version 17.6

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET transaction_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

--
-- Name: calculate_bmi(double precision, double precision); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.calculate_bmi(user_weight double precision, user_height double precision) RETURNS double precision
    LANGUAGE plpgsql
    AS $$
BEGIN
IF user_weight <= 0 OR user_weight IS NULL OR user_height <= 0 OR user_height IS NULL THEN
RETURN 0;
END IF;
RETURN user_weight / ((user_height/100.0)*(user_height/100.0));
END;
$$;


ALTER FUNCTION public.calculate_bmi(user_weight double precision, user_height double precision) OWNER TO postgres;

--
-- Name: coach_adult_check_func(); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.coach_adult_check_func() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
DECLARE coach_birthday DATE;
BEGIN
SELECT birthday INTO coach_birthday FROM users WHERE users.user_id = NEW.user_id;
IF AGE(CURRENT_DATE, coach_birthday) < INTERVAL '18 years' THEN
RAISE EXCEPTION 'Вік тренера не може бути менше 18';
END IF;
RETURN NEW;
END;
$$;


ALTER FUNCTION public.coach_adult_check_func() OWNER TO postgres;

--
-- Name: get_progress_history(integer); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.get_progress_history(input_user_id integer, OUT progress_date date, OUT weight smallint, OUT height smallint, OUT body_fat_percentage smallint) RETURNS SETOF record
    LANGUAGE plpgsql
    AS $$
BEGIN
RETURN QUERY SELECT p.progress_date, p.weight, p.height, p.body_fat_percentage FROM progress p
WHERE input_user_id = p.user_id
ORDER BY progress_date DESC;
END;
$$;


ALTER FUNCTION public.get_progress_history(input_user_id integer, OUT progress_date date, OUT weight smallint, OUT height smallint, OUT body_fat_percentage smallint) OWNER TO postgres;

--
-- Name: get_top_coaches(integer); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.get_top_coaches(top_count integer, OUT coach_name text, OUT clients_count bigint) RETURNS SETOF record
    LANGUAGE plpgsql
    AS $$
BEGIN
RETURN QUERY SELECT (users.first_name || ' ' || users.last_name), COUNT(users_coaches.user_id) FROM coaches
JOIN users ON users.user_id = coaches.user_id
JOIN users_coaches ON users_coaches.coach_id = coaches.coach_id
GROUP BY users.first_name, users.last_name, users.user_id
ORDER BY COUNT(users_coaches.user_id) DESC
LIMIT top_count;
END;
$$;


ALTER FUNCTION public.get_top_coaches(top_count integer, OUT coach_name text, OUT clients_count bigint) OWNER TO postgres;

--
-- Name: prog_date_check(); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.prog_date_check() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
IF NEW.progress_date > CURRENT_DATE THEN
RAISE EXCEPTION 'Ведена дата більша поточної';
END IF;
RETURN NEW;
END;
$$;


ALTER FUNCTION public.prog_date_check() OWNER TO postgres;

--
-- Name: workout_duration(); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.workout_duration() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
DECLARE
temp_workout_id INTEGER;
total_duration_seconds INTEGER;
BEGIN
IF TG_OP = 'DELETE' THEN
temp_workout_id := OLD.workout_id;
ELSE
temp_workout_id := NEW.workout_id;
END IF;
SELECT SUM(duration_seconds) INTO total_duration_seconds
FROM exercise_report WHERE workout_id = temp_workout_id;
IF total_duration_seconds IS NULL THEN
total_duration_seconds := 0;
ELSE
total_duration_seconds := CEIL(total_duration_seconds / 60.0);
END IF;
UPDATE workouts SET duration_minutes = total_duration_seconds
WHERE workout_id = temp_workout_id;
RETURN NEW;
END;
$$;


ALTER FUNCTION public.workout_duration() OWNER TO postgres;

SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: coaches; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.coaches (
    coach_id integer NOT NULL,
    specialisation character varying(50),
    biography text,
    user_id integer NOT NULL
);


ALTER TABLE public.coaches OWNER TO postgres;

--
-- Name: coaches_coach_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.coaches_coach_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.coaches_coach_id_seq OWNER TO postgres;

--
-- Name: coaches_coach_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.coaches_coach_id_seq OWNED BY public.coaches.coach_id;


--
-- Name: content_resource; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.content_resource (
    educational_content_id integer NOT NULL,
    resource_type_id integer NOT NULL,
    resource text
);


ALTER TABLE public.content_resource OWNER TO postgres;

--
-- Name: educational_content; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.educational_content (
    educational_content_id integer NOT NULL,
    edu_name character varying(20) NOT NULL,
    category character varying(20),
    coach_id integer NOT NULL
);


ALTER TABLE public.educational_content OWNER TO postgres;

--
-- Name: educational_content_educational_content_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.educational_content_educational_content_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.educational_content_educational_content_id_seq OWNER TO postgres;

--
-- Name: educational_content_educational_content_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.educational_content_educational_content_id_seq OWNED BY public.educational_content.educational_content_id;


--
-- Name: equipment; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.equipment (
    equipment_id integer NOT NULL,
    equipment_name character varying(20) NOT NULL,
    equipment_type character varying(20),
    description text
);


ALTER TABLE public.equipment OWNER TO postgres;

--
-- Name: equipment_equipment_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.equipment_equipment_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.equipment_equipment_id_seq OWNER TO postgres;

--
-- Name: equipment_equipment_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.equipment_equipment_id_seq OWNED BY public.equipment.equipment_id;


--
-- Name: exercise_report; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.exercise_report (
    exercise_report_id integer NOT NULL,
    duration_seconds smallint,
    exercise_sets smallint,
    exercise_reps smallint,
    workout_id integer NOT NULL,
    exercise_id integer NOT NULL,
    CONSTRAINT check_duration CHECK ((duration_seconds > 0)),
    CONSTRAINT check_reps CHECK ((exercise_reps > 0)),
    CONSTRAINT check_sets CHECK ((exercise_sets > 0))
);


ALTER TABLE public.exercise_report OWNER TO postgres;

--
-- Name: exercise_report_exercise_report_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.exercise_report_exercise_report_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.exercise_report_exercise_report_id_seq OWNER TO postgres;

--
-- Name: exercise_report_exercise_report_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.exercise_report_exercise_report_id_seq OWNED BY public.exercise_report.exercise_report_id;


--
-- Name: exercises; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.exercises (
    exercise_id integer NOT NULL,
    exercise_name character varying(25) NOT NULL,
    description text
);


ALTER TABLE public.exercises OWNER TO postgres;

--
-- Name: exercises_equipment; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.exercises_equipment (
    exercise_id integer NOT NULL,
    equipment_id integer NOT NULL
);


ALTER TABLE public.exercises_equipment OWNER TO postgres;

--
-- Name: exercises_exercise_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.exercises_exercise_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.exercises_exercise_id_seq OWNER TO postgres;

--
-- Name: exercises_exercise_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.exercises_exercise_id_seq OWNED BY public.exercises.exercise_id;


--
-- Name: exercises_muscles; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.exercises_muscles (
    exercise_id integer NOT NULL,
    muscle_id integer NOT NULL
);


ALTER TABLE public.exercises_muscles OWNER TO postgres;

--
-- Name: meals; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.meals (
    meal_id integer NOT NULL,
    meal_name character varying(30) NOT NULL,
    calorie_per_100g smallint,
    protein_per_100g smallint,
    carbs_per_100g smallint,
    fats_per_100g smallint,
    CONSTRAINT check_calories CHECK ((calorie_per_100g >= 0)),
    CONSTRAINT check_carbs CHECK ((carbs_per_100g >= 0)),
    CONSTRAINT check_fats CHECK ((fats_per_100g >= 0)),
    CONSTRAINT check_protein CHECK ((protein_per_100g >= 0))
);


ALTER TABLE public.meals OWNER TO postgres;

--
-- Name: meals_meal_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.meals_meal_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.meals_meal_id_seq OWNER TO postgres;

--
-- Name: meals_meal_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.meals_meal_id_seq OWNED BY public.meals.meal_id;


--
-- Name: muscles; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.muscles (
    muscle_id integer NOT NULL,
    muscle_name character varying(25) NOT NULL
);


ALTER TABLE public.muscles OWNER TO postgres;

--
-- Name: muscles_muscle_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.muscles_muscle_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.muscles_muscle_id_seq OWNER TO postgres;

--
-- Name: muscles_muscle_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.muscles_muscle_id_seq OWNED BY public.muscles.muscle_id;


--
-- Name: nutrition; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.nutrition (
    nutrition_id integer NOT NULL,
    nutrition_date date NOT NULL,
    meal_type character varying(20),
    user_id integer NOT NULL,
    CONSTRAINT check_date CHECK ((nutrition_date <= CURRENT_DATE))
);


ALTER TABLE public.nutrition OWNER TO postgres;

--
-- Name: nutrition_details; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.nutrition_details (
    nutrition_id integer NOT NULL,
    meal_id integer NOT NULL
);


ALTER TABLE public.nutrition_details OWNER TO postgres;

--
-- Name: nutrition_nutrition_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.nutrition_nutrition_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.nutrition_nutrition_id_seq OWNER TO postgres;

--
-- Name: nutrition_nutrition_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.nutrition_nutrition_id_seq OWNED BY public.nutrition.nutrition_id;


--
-- Name: progress; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.progress (
    progress_id integer NOT NULL,
    progress_date date NOT NULL,
    weight smallint,
    height smallint,
    body_fat_percentage smallint,
    notes text,
    user_id integer NOT NULL,
    CONSTRAINT check_body_fat_percentage CHECK (((body_fat_percentage >= 0) AND (body_fat_percentage <= 100))),
    CONSTRAINT check_date CHECK ((progress_date <= CURRENT_DATE)),
    CONSTRAINT check_height CHECK ((height > 0)),
    CONSTRAINT check_weight CHECK ((weight > 0))
);


ALTER TABLE public.progress OWNER TO postgres;

--
-- Name: progress_progress_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.progress_progress_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.progress_progress_id_seq OWNER TO postgres;

--
-- Name: progress_progress_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.progress_progress_id_seq OWNED BY public.progress.progress_id;


--
-- Name: resource_types; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.resource_types (
    resource_type_id integer NOT NULL,
    type_name character varying(20) NOT NULL
);


ALTER TABLE public.resource_types OWNER TO postgres;

--
-- Name: resource_types_resource_type_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.resource_types_resource_type_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.resource_types_resource_type_id_seq OWNER TO postgres;

--
-- Name: resource_types_resource_type_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.resource_types_resource_type_id_seq OWNED BY public.resource_types.resource_type_id;


--
-- Name: users; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.users (
    user_id integer NOT NULL,
    login character varying(20) NOT NULL,
    email character varying(30) NOT NULL,
    password_users character varying(25) NOT NULL,
    last_name character varying(20) NOT NULL,
    first_name character varying(20) NOT NULL,
    third_name character varying(20),
    gender character(1),
    birthday date,
    CONSTRAINT check_birthday CHECK (((birthday <= CURRENT_DATE) AND (birthday > '1900-01-01'::date))),
    CONSTRAINT check_email CHECK (((email)::text ~~ '%@%'::text)),
    CONSTRAINT users_gender_check CHECK (((gender = 'M'::bpchar) OR (gender = 'F'::bpchar)))
);


ALTER TABLE public.users OWNER TO postgres;

--
-- Name: users_coaches; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.users_coaches (
    user_id integer NOT NULL,
    coach_id integer NOT NULL
);


ALTER TABLE public.users_coaches OWNER TO postgres;

--
-- Name: users_user_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.users_user_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.users_user_id_seq OWNER TO postgres;

--
-- Name: users_user_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.users_user_id_seq OWNED BY public.users.user_id;


--
-- Name: workouts; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.workouts (
    workout_id integer NOT NULL,
    workout_date date NOT NULL,
    duration_minutes smallint,
    notes text,
    user_id integer NOT NULL,
    coach_id integer
);


ALTER TABLE public.workouts OWNER TO postgres;

--
-- Name: workouts_workout_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.workouts_workout_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.workouts_workout_id_seq OWNER TO postgres;

--
-- Name: workouts_workout_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.workouts_workout_id_seq OWNED BY public.workouts.workout_id;


--
-- Name: coaches coach_id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.coaches ALTER COLUMN coach_id SET DEFAULT nextval('public.coaches_coach_id_seq'::regclass);


--
-- Name: educational_content educational_content_id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.educational_content ALTER COLUMN educational_content_id SET DEFAULT nextval('public.educational_content_educational_content_id_seq'::regclass);


--
-- Name: equipment equipment_id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.equipment ALTER COLUMN equipment_id SET DEFAULT nextval('public.equipment_equipment_id_seq'::regclass);


--
-- Name: exercise_report exercise_report_id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.exercise_report ALTER COLUMN exercise_report_id SET DEFAULT nextval('public.exercise_report_exercise_report_id_seq'::regclass);


--
-- Name: exercises exercise_id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.exercises ALTER COLUMN exercise_id SET DEFAULT nextval('public.exercises_exercise_id_seq'::regclass);


--
-- Name: meals meal_id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.meals ALTER COLUMN meal_id SET DEFAULT nextval('public.meals_meal_id_seq'::regclass);


--
-- Name: muscles muscle_id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.muscles ALTER COLUMN muscle_id SET DEFAULT nextval('public.muscles_muscle_id_seq'::regclass);


--
-- Name: nutrition nutrition_id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.nutrition ALTER COLUMN nutrition_id SET DEFAULT nextval('public.nutrition_nutrition_id_seq'::regclass);


--
-- Name: progress progress_id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.progress ALTER COLUMN progress_id SET DEFAULT nextval('public.progress_progress_id_seq'::regclass);


--
-- Name: resource_types resource_type_id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.resource_types ALTER COLUMN resource_type_id SET DEFAULT nextval('public.resource_types_resource_type_id_seq'::regclass);


--
-- Name: users user_id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.users ALTER COLUMN user_id SET DEFAULT nextval('public.users_user_id_seq'::regclass);


--
-- Name: workouts workout_id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.workouts ALTER COLUMN workout_id SET DEFAULT nextval('public.workouts_workout_id_seq'::regclass);


--
-- Name: coaches coaches_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.coaches
    ADD CONSTRAINT coaches_pkey PRIMARY KEY (coach_id);


--
-- Name: coaches coaches_user_id_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.coaches
    ADD CONSTRAINT coaches_user_id_key UNIQUE (user_id);


--
-- Name: content_resource content_resource_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.content_resource
    ADD CONSTRAINT content_resource_pkey PRIMARY KEY (educational_content_id, resource_type_id);


--
-- Name: educational_content educational_content_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.educational_content
    ADD CONSTRAINT educational_content_pkey PRIMARY KEY (educational_content_id);


--
-- Name: equipment equipment_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.equipment
    ADD CONSTRAINT equipment_pkey PRIMARY KEY (equipment_id);


--
-- Name: exercise_report exercise_report_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.exercise_report
    ADD CONSTRAINT exercise_report_pkey PRIMARY KEY (exercise_report_id);


--
-- Name: exercises_equipment exercises_equipment_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.exercises_equipment
    ADD CONSTRAINT exercises_equipment_pkey PRIMARY KEY (exercise_id, equipment_id);


--
-- Name: exercises_muscles exercises_muscles_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.exercises_muscles
    ADD CONSTRAINT exercises_muscles_pkey PRIMARY KEY (exercise_id, muscle_id);


--
-- Name: exercises exercises_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.exercises
    ADD CONSTRAINT exercises_pkey PRIMARY KEY (exercise_id);


--
-- Name: meals meals_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.meals
    ADD CONSTRAINT meals_pkey PRIMARY KEY (meal_id);


--
-- Name: muscles muscles_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.muscles
    ADD CONSTRAINT muscles_pkey PRIMARY KEY (muscle_id);


--
-- Name: nutrition_details nutrition_details_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.nutrition_details
    ADD CONSTRAINT nutrition_details_pkey PRIMARY KEY (nutrition_id, meal_id);


--
-- Name: nutrition nutrition_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.nutrition
    ADD CONSTRAINT nutrition_pkey PRIMARY KEY (nutrition_id);


--
-- Name: progress progress_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.progress
    ADD CONSTRAINT progress_pkey PRIMARY KEY (progress_id);


--
-- Name: resource_types resource_types_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.resource_types
    ADD CONSTRAINT resource_types_pkey PRIMARY KEY (resource_type_id);


--
-- Name: users_coaches users_coaches_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.users_coaches
    ADD CONSTRAINT users_coaches_pkey PRIMARY KEY (user_id, coach_id);


--
-- Name: users users_email_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_email_key UNIQUE (email);


--
-- Name: users users_login_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_login_key UNIQUE (login);


--
-- Name: users users_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_pkey PRIMARY KEY (user_id);


--
-- Name: workouts workouts_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.workouts
    ADD CONSTRAINT workouts_pkey PRIMARY KEY (workout_id);


--
-- Name: coaches coach_adult_check; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER coach_adult_check BEFORE INSERT ON public.coaches FOR EACH ROW EXECUTE FUNCTION public.coach_adult_check_func();


--
-- Name: progress progress_date_check; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER progress_date_check BEFORE INSERT OR UPDATE ON public.progress FOR EACH ROW EXECUTE FUNCTION public.prog_date_check();


--
-- Name: exercise_report workout_duration_update; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER workout_duration_update AFTER INSERT OR DELETE OR UPDATE ON public.exercise_report FOR EACH ROW EXECUTE FUNCTION public.workout_duration();


--
-- Name: coaches coach_user_fk; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.coaches
    ADD CONSTRAINT coach_user_fk FOREIGN KEY (user_id) REFERENCES public.users(user_id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: content_resource content_resource_fk1; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.content_resource
    ADD CONSTRAINT content_resource_fk1 FOREIGN KEY (educational_content_id) REFERENCES public.educational_content(educational_content_id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: content_resource content_resource_fk2; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.content_resource
    ADD CONSTRAINT content_resource_fk2 FOREIGN KEY (resource_type_id) REFERENCES public.resource_types(resource_type_id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: educational_content edu_coaches_fk; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.educational_content
    ADD CONSTRAINT edu_coaches_fk FOREIGN KEY (coach_id) REFERENCES public.coaches(coach_id) ON UPDATE CASCADE ON DELETE SET NULL;


--
-- Name: exercises_equipment exercises_equipment_fk1; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.exercises_equipment
    ADD CONSTRAINT exercises_equipment_fk1 FOREIGN KEY (exercise_id) REFERENCES public.exercises(exercise_id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: exercises_equipment exercises_equipment_fk2; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.exercises_equipment
    ADD CONSTRAINT exercises_equipment_fk2 FOREIGN KEY (equipment_id) REFERENCES public.equipment(equipment_id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: exercises_muscles exercises_muscles_fk1; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.exercises_muscles
    ADD CONSTRAINT exercises_muscles_fk1 FOREIGN KEY (exercise_id) REFERENCES public.exercises(exercise_id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: exercises_muscles exercises_muscles_fk2; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.exercises_muscles
    ADD CONSTRAINT exercises_muscles_fk2 FOREIGN KEY (muscle_id) REFERENCES public.muscles(muscle_id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: nutrition_details nutrition_details_fk1; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.nutrition_details
    ADD CONSTRAINT nutrition_details_fk1 FOREIGN KEY (nutrition_id) REFERENCES public.nutrition(nutrition_id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: nutrition_details nutrition_details_fk2; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.nutrition_details
    ADD CONSTRAINT nutrition_details_fk2 FOREIGN KEY (meal_id) REFERENCES public.meals(meal_id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: nutrition nutrition_users_fk; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.nutrition
    ADD CONSTRAINT nutrition_users_fk FOREIGN KEY (user_id) REFERENCES public.users(user_id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: progress progress_users_fk; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.progress
    ADD CONSTRAINT progress_users_fk FOREIGN KEY (user_id) REFERENCES public.users(user_id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: exercise_report report_exercises_fk; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.exercise_report
    ADD CONSTRAINT report_exercises_fk FOREIGN KEY (exercise_id) REFERENCES public.exercises(exercise_id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: exercise_report report_workouts_fk; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.exercise_report
    ADD CONSTRAINT report_workouts_fk FOREIGN KEY (workout_id) REFERENCES public.workouts(workout_id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: users_coaches users_coaches_fk1; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.users_coaches
    ADD CONSTRAINT users_coaches_fk1 FOREIGN KEY (user_id) REFERENCES public.users(user_id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: users_coaches users_coaches_fk2; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.users_coaches
    ADD CONSTRAINT users_coaches_fk2 FOREIGN KEY (coach_id) REFERENCES public.coaches(coach_id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: workouts workouts_coaches_fk; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.workouts
    ADD CONSTRAINT workouts_coaches_fk FOREIGN KEY (coach_id) REFERENCES public.coaches(coach_id) ON UPDATE CASCADE ON DELETE SET NULL;


--
-- Name: workouts workouts_users_fk; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.workouts
    ADD CONSTRAINT workouts_users_fk FOREIGN KEY (user_id) REFERENCES public.users(user_id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- PostgreSQL database dump complete
--
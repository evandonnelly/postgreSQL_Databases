--
-- PostgreSQL database dump
--

\restrict 8DKVi6KrldhYKnkkJIpUJU1nLj21ZaEQ8u8xtxuCxVnod0wFf7VxvKkFqfRcjeD

-- Dumped from database version 17.6
-- Dumped by pg_dump version 17.6

-- Started on 2025-08-26 10:33:01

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
-- TOC entry 2 (class 3079 OID 16477)
-- Name: pgcrypto; Type: EXTENSION; Schema: -; Owner: -
--

CREATE EXTENSION IF NOT EXISTS pgcrypto WITH SCHEMA public;


--
-- TOC entry 4968 (class 0 OID 0)
-- Dependencies: 2
-- Name: EXTENSION pgcrypto; Type: COMMENT; Schema: -; Owner: 
--

COMMENT ON EXTENSION pgcrypto IS 'cryptographic functions';


--
-- TOC entry 898 (class 1247 OID 16520)
-- Name: element_status; Type: TYPE; Schema: public; Owner: postgres
--

CREATE TYPE public.element_status AS ENUM (
    'pending',
    'active',
    'disabled',
    'snoozed',
    'blocked'
);


ALTER TYPE public.element_status OWNER TO postgres;

--
-- TOC entry 895 (class 1247 OID 16461)
-- Name: element_type; Type: TYPE; Schema: public; Owner: postgres
--

CREATE TYPE public.element_type AS ENUM (
    'to_do',
    'recurring',
    'break'
);


ALTER TYPE public.element_type OWNER TO postgres;

--
-- TOC entry 901 (class 1247 OID 16549)
-- Name: recurrence_type; Type: TYPE; Schema: public; Owner: postgres
--

CREATE TYPE public.recurrence_type AS ENUM (
    'discrete',
    'continuous',
    'temporal'
);


ALTER TYPE public.recurrence_type OWNER TO postgres;

--
-- TOC entry 257 (class 1255 OID 16515)
-- Name: create_default_general_unit(); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.create_default_general_unit() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
begin
	INSERT into units_list (unit_id, parent_module_id, unit_title, score_weight)
	values (gen_random_uuid(), new.module_id, new.module_title, 100.00);
	return new;
end;

$$;


ALTER FUNCTION public.create_default_general_unit() OWNER TO postgres;

SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- TOC entry 218 (class 1259 OID 16392)
-- Name: elements_list; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.elements_list (
    element_id uuid DEFAULT public.gen_random_uuid() NOT NULL,
    element_title text NOT NULL,
    point_value numeric(6,2),
    due_date timestamp without time zone,
    parent_module_id uuid NOT NULL,
    parent_unit_id uuid NOT NULL,
    time_estimate interval NOT NULL,
    element_type public.element_type DEFAULT 'to_do'::public.element_type NOT NULL,
    recurring_interval interval,
    crunch smallint,
    priority numeric,
    extra_credit boolean DEFAULT false NOT NULL,
    status public.element_status DEFAULT 'active'::public.element_status NOT NULL,
    total_elapsed_time interval,
    session_start_time timestamp without time zone,
    previous_elapsed_time character varying,
    work_minutes_remaining smallint,
    pomodoros_remaining smallint,
    recurrence_type public.recurrence_type,
    discrete_reccurence_value smallint,
    continuous_recurrence_value text,
    temporal_recurrence_value interval,
    CONSTRAINT due_date_required_for_todo CHECK (((element_type = ANY (ARRAY['recurring'::public.element_type, 'break'::public.element_type])) OR (due_date IS NOT NULL))),
    CONSTRAINT point_value_required_for_todo CHECK (((element_type <> 'to_do'::public.element_type) OR (point_value IS NOT NULL)))
);


ALTER TABLE public.elements_list OWNER TO postgres;

--
-- TOC entry 4969 (class 0 OID 0)
-- Dependencies: 218
-- Name: TABLE elements_list; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON TABLE public.elements_list IS 'List of elements/assignments within a unit.';


--
-- TOC entry 4970 (class 0 OID 0)
-- Dependencies: 218
-- Name: COLUMN elements_list.element_id; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.elements_list.element_id IS 'Primary key for referencing the specific element';


--
-- TOC entry 4971 (class 0 OID 0)
-- Dependencies: 218
-- Name: COLUMN elements_list.element_title; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.elements_list.element_title IS 'The title of an assignment or task (i.e. "Discussion Post 4", "Laundry", etc.)';


--
-- TOC entry 4972 (class 0 OID 0)
-- Dependencies: 218
-- Name: COLUMN elements_list.point_value; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.elements_list.point_value IS 'For assignments (or tasks that use a literal point value), this field contains the point value itself. For more subjective tasks (such as a chore), the user can either determine their own scoring system or leave the point value blank and have them recur regularly regardless of score.';


--
-- TOC entry 4973 (class 0 OID 0)
-- Dependencies: 218
-- Name: COLUMN elements_list.due_date; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.elements_list.due_date IS 'The date and type by which a task is meant to be completed.';


--
-- TOC entry 4974 (class 0 OID 0)
-- Dependencies: 218
-- Name: COLUMN elements_list.parent_module_id; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.elements_list.parent_module_id IS 'The UUID of the module that a given task belongs to.';


--
-- TOC entry 4975 (class 0 OID 0)
-- Dependencies: 218
-- Name: COLUMN elements_list.parent_unit_id; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.elements_list.parent_unit_id IS 'The UUID of the unit that a given task belongs to.';


--
-- TOC entry 4976 (class 0 OID 0)
-- Dependencies: 218
-- Name: COLUMN elements_list.time_estimate; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.elements_list.time_estimate IS 'The estimated amount of time that a task is meant to take to complete.';


--
-- TOC entry 4977 (class 0 OID 0)
-- Dependencies: 218
-- Name: COLUMN elements_list.element_type; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.elements_list.element_type IS '"to_do" = one time task; "recurring" = repeated tasks; "break" = relaxing task meant to break up schedule.';


--
-- TOC entry 4978 (class 0 OID 0)
-- Dependencies: 218
-- Name: COLUMN elements_list.recurring_interval; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.elements_list.recurring_interval IS 'The interval of time along which a task is repeated x times.';


--
-- TOC entry 4979 (class 0 OID 0)
-- Dependencies: 218
-- Name: COLUMN elements_list.crunch; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.elements_list.crunch IS 'The number of minutes that the estimated schedule exceeds the deadline within the work window.';


--
-- TOC entry 4980 (class 0 OID 0)
-- Dependencies: 218
-- Name: COLUMN elements_list.priority; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.elements_list.priority IS 'The calculated priority level of an element. Higher number should be done first.';


--
-- TOC entry 4981 (class 0 OID 0)
-- Dependencies: 218
-- Name: COLUMN elements_list.extra_credit; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.elements_list.extra_credit IS 'Whether or not the element is extra credit.';


--
-- TOC entry 4982 (class 0 OID 0)
-- Dependencies: 218
-- Name: COLUMN elements_list.status; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.elements_list.status IS 'pending, active, snoozed, disabled, or blocked';


--
-- TOC entry 4983 (class 0 OID 0)
-- Dependencies: 218
-- Name: COLUMN elements_list.total_elapsed_time; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.elements_list.total_elapsed_time IS 'The total amount of time that the task has been active.';


--
-- TOC entry 4984 (class 0 OID 0)
-- Dependencies: 218
-- Name: COLUMN elements_list.session_start_time; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.elements_list.session_start_time IS 'The exact time when the element''s status changed to "active".';


--
-- TOC entry 4985 (class 0 OID 0)
-- Dependencies: 218
-- Name: COLUMN elements_list.previous_elapsed_time; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.elements_list.previous_elapsed_time IS 'The previous total_elapsed_time value as a backup incase the user would like to undo a change.';


--
-- TOC entry 4986 (class 0 OID 0)
-- Dependencies: 218
-- Name: COLUMN elements_list.work_minutes_remaining; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.elements_list.work_minutes_remaining IS 'Number of minutes remaining within the work window until the due date.';


--
-- TOC entry 4987 (class 0 OID 0)
-- Dependencies: 218
-- Name: COLUMN elements_list.pomodoros_remaining; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.elements_list.pomodoros_remaining IS 'Number of pomodoros remaining within the work window until the due date.';


--
-- TOC entry 4988 (class 0 OID 0)
-- Dependencies: 218
-- Name: COLUMN elements_list.recurrence_type; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.elements_list.recurrence_type IS 'If an element is recurring, set the type of recurrence. Options: discrete (i.e. play 3 games of chess), continuous (i.e. run until you''re tired), or temporal (i.e. read for 30 minutes).';


--
-- TOC entry 4989 (class 0 OID 0)
-- Dependencies: 218
-- Name: COLUMN elements_list.discrete_reccurence_value; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.elements_list.discrete_reccurence_value IS 'When using discrete type reccurence. Represents the number of recurrences in a time window (ex: "3 times per day")';


--
-- TOC entry 4990 (class 0 OID 0)
-- Dependencies: 218
-- Name: COLUMN elements_list.continuous_recurrence_value; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.elements_list.continuous_recurrence_value IS 'When using continuous recurrence. Represents the goal of a continous action (ex: "...until I fall asleep").';


--
-- TOC entry 4991 (class 0 OID 0)
-- Dependencies: 218
-- Name: COLUMN elements_list.temporal_recurrence_value; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.elements_list.temporal_recurrence_value IS 'When using temporal recurrence. Represents the duration of a recurrence (ex: "30 minutes per day").';


--
-- TOC entry 219 (class 1259 OID 16399)
-- Name: modules_list; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.modules_list (
    module_id uuid DEFAULT public.gen_random_uuid() NOT NULL,
    module_title text NOT NULL,
    total_module_crunch smallint
);


ALTER TABLE public.modules_list OWNER TO postgres;

--
-- TOC entry 4992 (class 0 OID 0)
-- Dependencies: 219
-- Name: TABLE modules_list; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON TABLE public.modules_list IS 'Represents the highest level of organization (ex: college course, area of life, etc.)';


--
-- TOC entry 4993 (class 0 OID 0)
-- Dependencies: 219
-- Name: COLUMN modules_list.module_id; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.modules_list.module_id IS 'UUID used for foreign reference keys in other tables.';


--
-- TOC entry 4994 (class 0 OID 0)
-- Dependencies: 219
-- Name: COLUMN modules_list.module_title; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.modules_list.module_title IS 'Module title (ex: BIO 206, House Work, etc.)';


--
-- TOC entry 4995 (class 0 OID 0)
-- Dependencies: 219
-- Name: COLUMN modules_list.total_module_crunch; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.modules_list.total_module_crunch IS 'The number of minutes into crunch of a given module. Represents the minutes past the deadline within the working window.';


--
-- TOC entry 220 (class 1259 OID 16406)
-- Name: units_list; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.units_list (
    unit_id uuid DEFAULT public.gen_random_uuid() NOT NULL,
    unit_title text NOT NULL,
    parent_module_id uuid NOT NULL,
    score_weight numeric(5,2) NOT NULL,
    default_time_estimate interval,
    total_unit_crunch integer,
    total_points integer,
    unit_weight_coefficient integer,
    CONSTRAINT valid_percent_score_weight CHECK (((score_weight >= (0)::numeric) AND (score_weight <= (100)::numeric)))
);


ALTER TABLE public.units_list OWNER TO postgres;

--
-- TOC entry 4996 (class 0 OID 0)
-- Dependencies: 220
-- Name: TABLE units_list; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON TABLE public.units_list IS 'Second level down organizational unit. Meant to represent a section of a college course or a spcific type of house work, for example.';


--
-- TOC entry 4997 (class 0 OID 0)
-- Dependencies: 220
-- Name: COLUMN units_list.total_points; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.units_list.total_points IS 'The total number of points of every element associated with this unit.';


--
-- TOC entry 4998 (class 0 OID 0)
-- Dependencies: 220
-- Name: COLUMN units_list.unit_weight_coefficient; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.units_list.unit_weight_coefficient IS 'The percent value with which to scale the the weight (i.e. importance) of the unit if so desired by the user.';


--
-- TOC entry 4960 (class 0 OID 16392)
-- Dependencies: 218
-- Data for Name: elements_list; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.elements_list (element_id, element_title, point_value, due_date, parent_module_id, parent_unit_id, time_estimate, element_type, recurring_interval, crunch, priority, extra_credit, status, total_elapsed_time, session_start_time, previous_elapsed_time, work_minutes_remaining, pomodoros_remaining, recurrence_type, discrete_reccurence_value, continuous_recurrence_value, temporal_recurrence_value) FROM stdin;
da7fa31c-1098-4545-aa04-f28dc187c383	Reading Response #1	5.00	2025-08-28 11:59:00	20c32375-9d37-4657-8473-9b5767f27ae3	21ecf156-c062-47d8-baff-a239983db753	02:00:00	to_do	\N	\N	\N	f	pending	\N	\N	\N	\N	\N	\N	\N	\N	\N
70b20c2f-86c4-4360-922a-b13a5a66d94c	Discussion Post #1	5.00	2025-09-02 11:59:00	20c32375-9d37-4657-8473-9b5767f27ae3	4f286e08-ff63-426a-ad59-0fde456b425b	01:00:00	to_do	\N	\N	\N	f	pending	\N	\N	\N	\N	\N	\N	\N	\N	\N
957c0a05-8a4a-464d-b1a6-f01f80eaabaa	Reading Response #2	5.00	2025-09-10 11:59:00	20c32375-9d37-4657-8473-9b5767f27ae3	21ecf156-c062-47d8-baff-a239983db753	02:00:00	to_do	\N	\N	\N	f	pending	\N	\N	\N	\N	\N	\N	\N	\N	\N
12dc0342-44d0-4bd8-9934-19db4f87403a	Group Project	10.00	2025-09-25 11:59:00	20c32375-9d37-4657-8473-9b5767f27ae3	905ba648-caf3-4c72-b3f5-72ea183a850d	06:00:00	to_do	\N	\N	\N	f	pending	\N	\N	\N	\N	\N	\N	\N	\N	\N
cf8c9773-841a-4479-8fca-88a379af4bd1	Reading Response #3	5.00	2025-10-01 11:59:00	20c32375-9d37-4657-8473-9b5767f27ae3	21ecf156-c062-47d8-baff-a239983db753	02:00:00	to_do	\N	\N	\N	f	pending	\N	\N	\N	\N	\N	\N	\N	\N	\N
5a00c3cf-9801-4be5-9444-ad00148d637a	Personal Philosophy Essay	10.00	2025-10-10 11:59:00	20c32375-9d37-4657-8473-9b5767f27ae3	905ba648-caf3-4c72-b3f5-72ea183a850d	05:00:00	to_do	\N	\N	\N	f	pending	\N	\N	\N	\N	\N	\N	\N	\N	\N
63baa38d-f5c3-4298-967f-a4938f083283	Philosophy in Media - Extra Credit	5.00	2025-10-20 11:59:00	20c32375-9d37-4657-8473-9b5767f27ae3	905ba648-caf3-4c72-b3f5-72ea183a850d	02:00:00	to_do	\N	\N	\N	t	pending	\N	\N	\N	\N	\N	\N	\N	\N	\N
5ecc3bf5-f71c-4feb-8605-a98da47543a5	Quiz #1	10.00	2025-09-05 16:00:00	20c32375-9d37-4657-8473-9b5767f27ae3	01737589-3d3e-4f47-88ec-834fef210381	01:30:00	to_do	\N	\N	\N	f	pending	\N	\N	\N	\N	\N	\N	\N	\N	\N
f44045a6-b22a-4fef-b11b-1d7c75e0aa0e	Dishes	\N	\N	da4e14fe-5b69-4896-9932-891cb0da559d	634bb009-2489-47ca-a352-13da57c18314	00:30:00	recurring	1 day	\N	\N	f	pending	\N	\N	\N	\N	\N	\N	\N	\N	\N
f68bf6ac-f9f9-4381-a22d-d75c5f5d45e3	Rocket League Training	\N	\N	775f8246-c6a8-4b15-a52c-33dd5ca4c8a9	87e93179-6977-4e18-90f6-eb70c1430cdd	00:30:00	break	1 day	\N	\N	f	pending	\N	\N	\N	\N	\N	\N	\N	\N	\N
64e337d8-0792-4afd-96b9-000bedcd371d	Midterm Exam (Study)	15.00	2025-09-15 14:00:00	20c32375-9d37-4657-8473-9b5767f27ae3	01737589-3d3e-4f47-88ec-834fef210381	06:00:00	to_do	\N	\N	\N	f	pending	\N	\N	\N	\N	\N	\N	\N	\N	\N
62c77aa0-04b4-4c7d-bcf8-69df3f96074a	Final Exam (Study)	15.00	2025-10-17 17:30:00	20c32375-9d37-4657-8473-9b5767f27ae3	01737589-3d3e-4f47-88ec-834fef210381	10:00:00	to_do	\N	\N	\N	f	pending	\N	\N	\N	\N	\N	\N	\N	\N	\N
093b54d8-5200-488c-91d8-e001c2788dcb	Lift Weights	\N	\N	da4e14fe-5b69-4896-9932-891cb0da559d	634bb009-2489-47ca-a352-13da57c18314	01:00:00	recurring	7 days	\N	\N	f	pending	\N	\N	\N	\N	\N	\N	\N	\N	\N
\.


--
-- TOC entry 4961 (class 0 OID 16399)
-- Dependencies: 219
-- Data for Name: modules_list; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.modules_list (module_id, module_title, total_module_crunch) FROM stdin;
da4e14fe-5b69-4896-9932-891cb0da559d	Housework	\N
20c32375-9d37-4657-8473-9b5767f27ae3	Philosophy 308	\N
775f8246-c6a8-4b15-a52c-33dd5ca4c8a9	Gaming	\N
\.


--
-- TOC entry 4962 (class 0 OID 16406)
-- Dependencies: 220
-- Data for Name: units_list; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.units_list (unit_id, unit_title, parent_module_id, score_weight, default_time_estimate, total_unit_crunch, total_points, unit_weight_coefficient) FROM stdin;
634bb009-2489-47ca-a352-13da57c18314	Housework	da4e14fe-5b69-4896-9932-891cb0da559d	100.00	\N	\N	\N	\N
87e93179-6977-4e18-90f6-eb70c1430cdd	Gaming	775f8246-c6a8-4b15-a52c-33dd5ca4c8a9	100.00	\N	\N	\N	\N
905ba648-caf3-4c72-b3f5-72ea183a850d	Projects	20c32375-9d37-4657-8473-9b5767f27ae3	20.00	\N	\N	\N	\N
01737589-3d3e-4f47-88ec-834fef210381	Exams	20c32375-9d37-4657-8473-9b5767f27ae3	40.00	\N	\N	\N	\N
4f286e08-ff63-426a-ad59-0fde456b425b	Discussion Posts	20c32375-9d37-4657-8473-9b5767f27ae3	30.00	\N	\N	\N	\N
21ecf156-c062-47d8-baff-a239983db753	Daily Practice	20c32375-9d37-4657-8473-9b5767f27ae3	10.00	\N	\N	\N	\N
\.


--
-- TOC entry 4806 (class 2606 OID 16398)
-- Name: elements_list element_id; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.elements_list
    ADD CONSTRAINT element_id PRIMARY KEY (element_id);


--
-- TOC entry 4808 (class 2606 OID 16405)
-- Name: modules_list module_id; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.modules_list
    ADD CONSTRAINT module_id PRIMARY KEY (module_id);


--
-- TOC entry 4810 (class 2606 OID 16412)
-- Name: units_list unit_id; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.units_list
    ADD CONSTRAINT unit_id PRIMARY KEY (unit_id);


--
-- TOC entry 4814 (class 2620 OID 16517)
-- Name: modules_list new_default_unit_in_new_module; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER new_default_unit_in_new_module AFTER INSERT ON public.modules_list FOR EACH ROW EXECUTE FUNCTION public.create_default_general_unit();


--
-- TOC entry 4999 (class 0 OID 0)
-- Dependencies: 4814
-- Name: TRIGGER new_default_unit_in_new_module ON modules_list; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON TRIGGER new_default_unit_in_new_module ON public.modules_list IS 'When creating a new module, automatically create a "General" unit as the default unit within the new module.';


--
-- TOC entry 4811 (class 2606 OID 16431)
-- Name: elements_list elements_list_modules_list_fk; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.elements_list
    ADD CONSTRAINT elements_list_modules_list_fk FOREIGN KEY (parent_module_id) REFERENCES public.modules_list(module_id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- TOC entry 4812 (class 2606 OID 16436)
-- Name: elements_list elements_list_units_list_fk; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.elements_list
    ADD CONSTRAINT elements_list_units_list_fk FOREIGN KEY (parent_unit_id) REFERENCES public.units_list(unit_id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- TOC entry 4813 (class 2606 OID 16441)
-- Name: units_list units_list_modules_list_fk; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.units_list
    ADD CONSTRAINT units_list_modules_list_fk FOREIGN KEY (parent_module_id) REFERENCES public.modules_list(module_id) ON UPDATE CASCADE ON DELETE CASCADE;


-- Completed on 2025-08-26 10:33:01

--
-- PostgreSQL database dump complete
--

\unrestrict 8DKVi6KrldhYKnkkJIpUJU1nLj21ZaEQ8u8xtxuCxVnod0wFf7VxvKkFqfRcjeD


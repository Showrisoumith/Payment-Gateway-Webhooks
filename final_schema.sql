--
-- PostgreSQL database dump
--

\restrict OzLRUDMSbDT1LyfyK03snbT5b8uzbWexbTb6r0J2SP8nZpG1anZNuXpRMde8SwA

-- Dumped from database version 15.15
-- Dumped by pg_dump version 15.15

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

--
-- Name: uuid-ossp; Type: EXTENSION; Schema: -; Owner: -
--

CREATE EXTENSION IF NOT EXISTS "uuid-ossp" WITH SCHEMA public;


--
-- Name: EXTENSION "uuid-ossp"; Type: COMMENT; Schema: -; Owner: 
--

COMMENT ON EXTENSION "uuid-ossp" IS 'generate universally unique identifiers (UUIDs)';


SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: idempotency_keys; Type: TABLE; Schema: public; Owner: gateway_user
--

CREATE TABLE public.idempotency_keys (
    key character varying(255) NOT NULL,
    merchant_id uuid NOT NULL,
    response jsonb NOT NULL,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP,
    expires_at timestamp with time zone NOT NULL
);


ALTER TABLE public.idempotency_keys OWNER TO gateway_user;

--
-- Name: merchants; Type: TABLE; Schema: public; Owner: gateway_user
--

CREATE TABLE public.merchants (
    id uuid DEFAULT public.uuid_generate_v4() NOT NULL,
    name character varying(255) NOT NULL,
    email character varying(255) NOT NULL,
    api_key character varying(64) NOT NULL,
    api_secret character varying(64) NOT NULL,
    webhook_url text,
    is_active boolean DEFAULT true,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


ALTER TABLE public.merchants OWNER TO gateway_user;

--
-- Name: orders; Type: TABLE; Schema: public; Owner: gateway_user
--

CREATE TABLE public.orders (
    id character varying(64) NOT NULL,
    merchant_id uuid NOT NULL,
    amount integer NOT NULL,
    currency character varying(3) DEFAULT 'INR'::character varying,
    receipt character varying(255),
    notes jsonb,
    status character varying(20) DEFAULT 'created'::character varying,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT orders_amount_check CHECK ((amount >= 100))
);


ALTER TABLE public.orders OWNER TO gateway_user;

--
-- Name: payments; Type: TABLE; Schema: public; Owner: gateway_user
--

CREATE TABLE public.payments (
    id character varying(64) NOT NULL,
    order_id character varying(64) NOT NULL,
    merchant_id uuid NOT NULL,
    amount integer NOT NULL,
    currency character varying(3) DEFAULT 'INR'::character varying,
    method character varying(20) NOT NULL,
    status character varying(20) DEFAULT 'processing'::character varying,
    vpa character varying(255),
    card_network character varying(20),
    card_last4 character varying(4),
    error_code character varying(50),
    error_description text,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


ALTER TABLE public.payments OWNER TO gateway_user;

--
-- Name: webhook_endpoints; Type: TABLE; Schema: public; Owner: gateway_user
--

CREATE TABLE public.webhook_endpoints (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    merchant_id uuid NOT NULL,
    url text NOT NULL,
    secret character varying(255) NOT NULL,
    is_active boolean DEFAULT true,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP
);


ALTER TABLE public.webhook_endpoints OWNER TO gateway_user;

--
-- Name: webhook_events; Type: TABLE; Schema: public; Owner: gateway_user
--

CREATE TABLE public.webhook_events (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    merchant_id uuid NOT NULL,
    event_type character varying(50) NOT NULL,
    payload jsonb NOT NULL,
    status character varying(20) DEFAULT 'pending'::character varying,
    attempts integer DEFAULT 0,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP,
    next_retry_at timestamp with time zone,
    last_attempt_at timestamp with time zone,
    response_code integer
);


ALTER TABLE public.webhook_events OWNER TO gateway_user;

--
-- Name: webhook_logs; Type: TABLE; Schema: public; Owner: gateway_user
--

CREATE TABLE public.webhook_logs (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    merchant_id uuid NOT NULL,
    event character varying(50) NOT NULL,
    payload jsonb NOT NULL,
    status character varying(20) DEFAULT 'pending'::character varying,
    attempts integer DEFAULT 0,
    last_attempt_at timestamp with time zone,
    next_retry_at timestamp with time zone,
    response_code integer,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP
);


ALTER TABLE public.webhook_logs OWNER TO gateway_user;

--
-- Name: idempotency_keys idempotency_keys_pkey; Type: CONSTRAINT; Schema: public; Owner: gateway_user
--

ALTER TABLE ONLY public.idempotency_keys
    ADD CONSTRAINT idempotency_keys_pkey PRIMARY KEY (key, merchant_id);


--
-- Name: merchants merchants_api_key_key; Type: CONSTRAINT; Schema: public; Owner: gateway_user
--

ALTER TABLE ONLY public.merchants
    ADD CONSTRAINT merchants_api_key_key UNIQUE (api_key);


--
-- Name: merchants merchants_email_key; Type: CONSTRAINT; Schema: public; Owner: gateway_user
--

ALTER TABLE ONLY public.merchants
    ADD CONSTRAINT merchants_email_key UNIQUE (email);


--
-- Name: merchants merchants_pkey; Type: CONSTRAINT; Schema: public; Owner: gateway_user
--

ALTER TABLE ONLY public.merchants
    ADD CONSTRAINT merchants_pkey PRIMARY KEY (id);


--
-- Name: orders orders_pkey; Type: CONSTRAINT; Schema: public; Owner: gateway_user
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_pkey PRIMARY KEY (id);


--
-- Name: payments payments_pkey; Type: CONSTRAINT; Schema: public; Owner: gateway_user
--

ALTER TABLE ONLY public.payments
    ADD CONSTRAINT payments_pkey PRIMARY KEY (id);


--
-- Name: webhook_endpoints webhook_endpoints_pkey; Type: CONSTRAINT; Schema: public; Owner: gateway_user
--

ALTER TABLE ONLY public.webhook_endpoints
    ADD CONSTRAINT webhook_endpoints_pkey PRIMARY KEY (id);


--
-- Name: webhook_events webhook_events_pkey; Type: CONSTRAINT; Schema: public; Owner: gateway_user
--

ALTER TABLE ONLY public.webhook_events
    ADD CONSTRAINT webhook_events_pkey PRIMARY KEY (id);


--
-- Name: webhook_logs webhook_logs_pkey; Type: CONSTRAINT; Schema: public; Owner: gateway_user
--

ALTER TABLE ONLY public.webhook_logs
    ADD CONSTRAINT webhook_logs_pkey PRIMARY KEY (id);


--
-- Name: idx_orders_merchant; Type: INDEX; Schema: public; Owner: gateway_user
--

CREATE INDEX idx_orders_merchant ON public.orders USING btree (merchant_id);


--
-- Name: idx_payments_merchant; Type: INDEX; Schema: public; Owner: gateway_user
--

CREATE INDEX idx_payments_merchant ON public.payments USING btree (merchant_id);


--
-- Name: idx_payments_order; Type: INDEX; Schema: public; Owner: gateway_user
--

CREATE INDEX idx_payments_order ON public.payments USING btree (order_id);


--
-- Name: idx_payments_status; Type: INDEX; Schema: public; Owner: gateway_user
--

CREATE INDEX idx_payments_status ON public.payments USING btree (status);


--
-- Name: idx_webhook_logs_merchant_id; Type: INDEX; Schema: public; Owner: gateway_user
--

CREATE INDEX idx_webhook_logs_merchant_id ON public.webhook_logs USING btree (merchant_id);


--
-- Name: idempotency_keys idempotency_keys_merchant_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: gateway_user
--

ALTER TABLE ONLY public.idempotency_keys
    ADD CONSTRAINT idempotency_keys_merchant_id_fkey FOREIGN KEY (merchant_id) REFERENCES public.merchants(id);


--
-- Name: orders orders_merchant_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: gateway_user
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_merchant_id_fkey FOREIGN KEY (merchant_id) REFERENCES public.merchants(id);


--
-- Name: payments payments_merchant_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: gateway_user
--

ALTER TABLE ONLY public.payments
    ADD CONSTRAINT payments_merchant_id_fkey FOREIGN KEY (merchant_id) REFERENCES public.merchants(id);


--
-- Name: payments payments_order_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: gateway_user
--

ALTER TABLE ONLY public.payments
    ADD CONSTRAINT payments_order_id_fkey FOREIGN KEY (order_id) REFERENCES public.orders(id);


--
-- Name: webhook_endpoints webhook_endpoints_merchant_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: gateway_user
--

ALTER TABLE ONLY public.webhook_endpoints
    ADD CONSTRAINT webhook_endpoints_merchant_id_fkey FOREIGN KEY (merchant_id) REFERENCES public.merchants(id);


--
-- Name: webhook_events webhook_events_merchant_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: gateway_user
--

ALTER TABLE ONLY public.webhook_events
    ADD CONSTRAINT webhook_events_merchant_id_fkey FOREIGN KEY (merchant_id) REFERENCES public.merchants(id);


--
-- Name: webhook_logs webhook_logs_merchant_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: gateway_user
--

ALTER TABLE ONLY public.webhook_logs
    ADD CONSTRAINT webhook_logs_merchant_id_fkey FOREIGN KEY (merchant_id) REFERENCES public.merchants(id);


--
-- PostgreSQL database dump complete
--

\unrestrict OzLRUDMSbDT1LyfyK03snbT5b8uzbWexbTb6r0J2SP8nZpG1anZNuXpRMde8SwA


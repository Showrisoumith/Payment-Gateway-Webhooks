--
-- PostgreSQL database dump
--

\restrict 2In35Yv6bAX631wGUcWievxhHYOJsbSldGc3btddYMTbYn0Q5MjY1FEGjAcB5SA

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
    response_code integer,
    last_error text,
    request_body jsonb,
    response_body text,
    updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    webhook_id uuid,
    url text,
    http_status integer,
    error_message text,
    status_code integer,
    next_attempt_at timestamp without time zone,
    idempotency_key text,
    event text,
    endpoint_id uuid,
    metadata jsonb,
    retry_count integer DEFAULT 0,
    scheduled_for timestamp without time zone,
    processed_at timestamp without time zone,
    delivered_at timestamp without time zone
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
-- Data for Name: idempotency_keys; Type: TABLE DATA; Schema: public; Owner: gateway_user
--

COPY public.idempotency_keys (key, merchant_id, response, created_at, expires_at) FROM stdin;
\.


--
-- Data for Name: merchants; Type: TABLE DATA; Schema: public; Owner: gateway_user
--

COPY public.merchants (id, name, email, api_key, api_secret, webhook_url, is_active, created_at, updated_at) FROM stdin;
550e8400-e29b-41d4-a716-446655440000	Test Merchant	test@example.com	key_test_abc123	secret_test_xyz789	\N	t	2026-01-17 05:34:27.114246	2026-01-17 05:34:27.114246
\.


--
-- Data for Name: orders; Type: TABLE DATA; Schema: public; Owner: gateway_user
--

COPY public.orders (id, merchant_id, amount, currency, receipt, notes, status, created_at, updated_at) FROM stdin;
ORDER_RECOVERY_01	550e8400-e29b-41d4-a716-446655440000	2500	INR	\N	\N	created	2026-01-17 05:37:42.604285	2026-01-17 05:37:42.604285
ORDER_HIGH_VAL_01	550e8400-e29b-41d4-a716-446655440000	250000	INR	\N	\N	created	2026-01-17 05:49:56.73516	2026-01-17 05:49:56.73516
\.


--
-- Data for Name: payments; Type: TABLE DATA; Schema: public; Owner: gateway_user
--

COPY public.payments (id, order_id, merchant_id, amount, currency, method, status, vpa, card_network, card_last4, error_code, error_description, created_at, updated_at) FROM stdin;
pay_U4GWYpcVqgg31Esw	ORDER_RECOVERY_01	550e8400-e29b-41d4-a716-446655440000	2500	INR	card	success	\N	visa	4242	\N	\N	2026-01-17 05:44:02.224956	2026-01-17 05:44:03.268458
pay_NFx6t3rQ9jYSixvU	ORDER_HIGH_VAL_01	550e8400-e29b-41d4-a716-446655440000	250000	INR	card	success	\N	visa	4242	\N	\N	2026-01-17 05:50:02.908878	2026-01-17 05:50:03.936818
\.


--
-- Data for Name: webhook_endpoints; Type: TABLE DATA; Schema: public; Owner: gateway_user
--

COPY public.webhook_endpoints (id, merchant_id, url, secret, is_active, created_at) FROM stdin;
\.


--
-- Data for Name: webhook_events; Type: TABLE DATA; Schema: public; Owner: gateway_user
--

COPY public.webhook_events (id, merchant_id, event_type, payload, status, attempts, created_at, next_retry_at, last_attempt_at, response_code, last_error, request_body, response_body, updated_at, webhook_id, url, http_status, error_message, status_code, next_attempt_at, idempotency_key, event, endpoint_id, metadata, retry_count, scheduled_for, processed_at, delivered_at) FROM stdin;
fd16114d-c964-4e07-aece-7057a1a2d7b8	550e8400-e29b-41d4-a716-446655440000	payment.success	{"data": {"id": "pay_U4GWYpcVqgg31Esw", "vpa": null, "amount": 2500, "method": "card", "status": "success", "currency": "INR", "order_id": "ORDER_RECOVERY_01", "card_last4": "4242", "created_at": "2026-01-17T05:44:02.224Z", "error_code": null, "updated_at": "2026-01-17T05:44:03.268Z", "merchant_id": "550e8400-e29b-41d4-a716-446655440000", "card_network": "visa", "error_description": null}, "event": "payment.success"}	failed	0	2026-01-17 05:44:03.287202+00	\N	\N	\N	No active webhook endpoint	\N	\N	2026-01-17 05:44:03.287202	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	\N	\N	\N
613edad0-ad2b-4849-9802-fee3b6271569	550e8400-e29b-41d4-a716-446655440000	payment.success	{"data": {"id": "pay_NFx6t3rQ9jYSixvU", "vpa": null, "amount": 250000, "method": "card", "status": "success", "currency": "INR", "order_id": "ORDER_HIGH_VAL_01", "card_last4": "4242", "created_at": "2026-01-17T05:50:02.908Z", "error_code": null, "updated_at": "2026-01-17T05:50:03.936Z", "merchant_id": "550e8400-e29b-41d4-a716-446655440000", "card_network": "visa", "error_description": null}, "event": "payment.success"}	failed	0	2026-01-17 05:50:03.938849+00	\N	\N	\N	No active webhook endpoint	\N	\N	2026-01-17 05:50:03.938849	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	\N	\N	\N
\.


--
-- Data for Name: webhook_logs; Type: TABLE DATA; Schema: public; Owner: gateway_user
--

COPY public.webhook_logs (id, merchant_id, event, payload, status, attempts, last_attempt_at, next_retry_at, response_code, created_at) FROM stdin;
\.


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

\unrestrict 2In35Yv6bAX631wGUcWievxhHYOJsbSldGc3btddYMTbYn0Q5MjY1FEGjAcB5SA


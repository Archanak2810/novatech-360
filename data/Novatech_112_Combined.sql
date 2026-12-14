-- Novatech Global Industries | Consolidated PostgreSQL staging script
-- Source: Novatech_112_CSV_Complete.zip, all 112 per-table SQL scripts
-- Run with psql from the extracted archive root (where CSV/ is located).
-- Example: psql -d novatech -f Novatech_112_Combined.sql
-- Use a new database or one without these tables; no existing objects are dropped.
-- All original table definitions and CSV copy commands are retained verbatim.
-- The original load_all.sql order is preserved within each section.
-- No foreign keys or original production DDL were supplied.
-- A transaction prevents a partially loaded database if any command fails.

\set ON_ERROR_STOP on
BEGIN;

-- 1. Create schemas
CREATE SCHEMA IF NOT EXISTS "master_data";
CREATE SCHEMA IF NOT EXISTS "organization";
CREATE SCHEMA IF NOT EXISTS "product";
CREATE SCHEMA IF NOT EXISTS "supplier";
CREATE SCHEMA IF NOT EXISTS "procurement";
CREATE SCHEMA IF NOT EXISTS "inventory";
CREATE SCHEMA IF NOT EXISTS "manufacturing";
CREATE SCHEMA IF NOT EXISTS "quality";
CREATE SCHEMA IF NOT EXISTS "sales";
CREATE SCHEMA IF NOT EXISTS "finance";

-- 2. Create tables

-- Schema: master_data

CREATE TABLE "master_data"."countries" (
"country_id" BIGINT PRIMARY KEY,
"country_code" TEXT,
"country_name" TEXT,
"region" TEXT,
"continent" TEXT,
"is_active" TEXT,
"created_at" TEXT,
"updated_at" TEXT
);

CREATE TABLE "master_data"."currencies" (
"currency_id" BIGINT PRIMARY KEY,
"currency_code" TEXT,
"currency_name" TEXT,
"currency_symbol" TEXT,
"decimal_places" TEXT,
"is_active" TEXT,
"created_at" TEXT,
"updated_at" TEXT
);

CREATE TABLE "master_data"."units_of_measure" (
"uom_id" BIGINT PRIMARY KEY,
"uom_code" TEXT,
"uom_name" TEXT,
"uom_category" TEXT,
"base_uom_id" BIGINT,
"conversion_to_base" TEXT,
"is_base_unit" TEXT,
"is_active" TEXT,
"created_at" TEXT,
"updated_at" TEXT,
"REFERENCES" TEXT
);

CREATE TABLE "master_data"."calendar" (
"date_id" BIGINT PRIMARY KEY,
"full_date" TEXT,
"day_number" TEXT,
"day_name" TEXT,
"day_of_week" TEXT,
"week_of_year" TEXT,
"month_number" TEXT,
"month_name" TEXT,
"quarter_number" TEXT,
"calendar_year" TEXT,
"financial_year" TEXT,
"financial_quarter" TEXT,
"is_weekend" TEXT,
"is_month_start" TEXT,
"is_month_end" TEXT,
"is_quarter_end" TEXT,
"is_year_end" TEXT
);

CREATE TABLE "master_data"."locations" (
"location_id" BIGINT PRIMARY KEY,
"location_code" TEXT,
"location_name" TEXT,
"location_type" TEXT,
"country_id" BIGINT,
"state_region" TEXT,
"city" TEXT,
"postal_code" TEXT,
"timezone_name" TEXT,
"latitude" TEXT,
"longitude" TEXT,
"is_active" TEXT,
"created_at" TEXT,
"updated_at" TEXT,
"REFERENCES" TEXT
);

CREATE TABLE "master_data"."exchange_rates" (
"rate_id" BIGINT PRIMARY KEY,
"from_currency_id" BIGINT,
"to_currency_id" BIGINT,
"rate_date" TEXT,
"rate_type" TEXT,
"exchange_rate" TEXT,
"rate_source" TEXT,
"created_at" TEXT,
"REFERENCES" TEXT,
"REFERENCES_2" TEXT
);

-- Schema: organization

CREATE TABLE "organization"."legal_entities" (
"legal_entity_id" BIGINT PRIMARY KEY,
"entity_code" TEXT,
"entity_name" TEXT,
"country_id" BIGINT,
"functional_currency_id" BIGINT,
"registration_number" TEXT,
"tax_registration_number" TEXT,
"incorporation_date" TEXT,
"entity_status" TEXT,
"created_at" TEXT,
"updated_at" TEXT
);

CREATE TABLE "organization"."plants" (
"plant_id" BIGINT PRIMARY KEY,
"plant_code" TEXT,
"plant_name" TEXT,
"legal_entity_id" BIGINT,
"location_id" BIGINT,
"plant_type" TEXT,
"production_capacity_units" TEXT,
"capacity_uom_id" BIGINT,
"opening_date" TEXT,
"plant_status" TEXT,
"created_at" TEXT,
"updated_at" TEXT
);

CREATE TABLE "organization"."departments" (
"department_id" BIGINT PRIMARY KEY,
"department_code" TEXT,
"department_name" TEXT,
"legal_entity_id" BIGINT,
"parent_department_id" BIGINT,
"department_type" TEXT,
"is_active" TEXT,
"created_at" TEXT,
"updated_at" TEXT
);

CREATE TABLE "organization"."employees" (
"employee_id" BIGINT PRIMARY KEY,
"employee_number" TEXT,
"legal_entity_id" BIGINT,
"department_id" BIGINT,
"plant_id" BIGINT,
"work_location_id" BIGINT,
"manager_employee_id" BIGINT,
"first_name" TEXT,
"middle_name" TEXT,
"last_name" TEXT,
"work_email" TEXT,
"employment_type" TEXT,
"job_title" TEXT,
"grade_code" TEXT,
"hire_date" TEXT,
"termination_date" TEXT,
"employment_status" TEXT,
"created_at" TEXT,
"updated_at" TEXT
);

CREATE TABLE "organization"."shifts" (
"shift_id" BIGINT PRIMARY KEY,
"shift_code" TEXT,
"shift_name" TEXT,
"start_time" TEXT,
"end_time" TEXT,
"break_minutes" TEXT,
"crosses_midnight" TEXT,
"is_active" TEXT
);

CREATE TABLE "organization"."employee_shift_assignments" (
"assignment_id" BIGINT PRIMARY KEY,
"employee_id" BIGINT,
"shift_id" BIGINT,
"plant_id" BIGINT,
"effective_from" TEXT,
"effective_to" TEXT,
"assignment_status" TEXT,
"created_at" TEXT
);

CREATE TABLE "organization"."employee_attendance" (
"attendance_id" BIGINT PRIMARY KEY,
"employee_id" BIGINT,
"attendance_date" TEXT,
"shift_id" BIGINT,
"plant_id" BIGINT,
"attendance_status" TEXT,
"check_in_at" TEXT,
"check_out_at" TEXT,
"overtime_minutes" TEXT,
"source_system" TEXT,
"created_at" TEXT
);

-- Schema: product

CREATE TABLE "product"."product_categories" (
"category_id" BIGINT PRIMARY KEY,
"category_code" TEXT,
"category_name" TEXT,
"parent_category_id" BIGINT,
"category_description" TEXT,
"is_active" TEXT,
"created_at" TEXT
);

CREATE TABLE "product"."product_families" (
"family_id" BIGINT PRIMARY KEY,
"family_code" TEXT,
"family_name" TEXT,
"category_id" BIGINT,
"family_description" TEXT,
"is_active" TEXT,
"created_at" TEXT
);

CREATE TABLE "product"."products" (
"product_id" BIGINT PRIMARY KEY,
"product_code" TEXT,
"product_name" TEXT,
"product_description" TEXT,
"category_id" BIGINT,
"family_id" BIGINT,
"product_type" TEXT,
"base_uom_id" BIGINT,
"inventory_item" TEXT,
"lot_controlled" TEXT,
"serial_controlled" TEXT,
"make_or_buy" TEXT,
"lifecycle_status" TEXT,
"launch_date" TEXT,
"discontinue_date" TEXT,
"created_at" TEXT,
"updated_at" TEXT
);

CREATE TABLE "product"."product_revisions" (
"product_revision_id" BIGINT PRIMARY KEY,
"product_id" BIGINT,
"revision_code" TEXT,
"revision_description" TEXT,
"effective_from" TEXT,
"effective_to" TEXT,
"revision_status" TEXT,
"approved_by_employee_id" BIGINT,
"approved_at" TEXT,
"created_at" TEXT
);

CREATE TABLE "product"."product_attributes" (
"attribute_id" BIGINT PRIMARY KEY,
"attribute_code" TEXT,
"attribute_name" TEXT,
"data_type" TEXT,
"uom_id" BIGINT,
"is_required" TEXT,
"is_active" TEXT,
"created_at" TEXT
);

CREATE TABLE "product"."product_attribute_values" (
"product_attribute_value_id" BIGINT PRIMARY KEY,
"product_id" BIGINT,
"product_revision_id" BIGINT,
"attribute_id" BIGINT,
"value_text" TEXT,
"value_number" TEXT,
"value_boolean" TEXT,
"value_date" TEXT,
"created_at" TEXT
);

CREATE TABLE "product"."bills_of_materials" (
"bom_id" BIGINT PRIMARY KEY,
"bom_code" TEXT,
"parent_product_id" BIGINT,
"parent_product_revision_id" BIGINT,
"bom_version" TEXT,
"bom_type" TEXT,
"output_quantity" TEXT,
"output_uom_id" BIGINT,
"effective_from" TEXT,
"effective_to" TEXT,
"bom_status" TEXT,
"created_at" TEXT,
"updated_at" TEXT
);

CREATE TABLE "product"."bom_components" (
"bom_component_id" BIGINT PRIMARY KEY,
"bom_id" BIGINT,
"line_number" TEXT,
"component_product_id" BIGINT,
"component_product_revision_id" BIGINT,
"quantity_per_output" TEXT,
"component_uom_id" BIGINT,
"scrap_percentage" TEXT,
"issue_method" TEXT,
"is_optional" TEXT,
"created_at" TEXT
);

CREATE TABLE "product"."product_plant_settings" (
"product_plant_setting_id" BIGINT PRIMARY KEY,
"product_id" BIGINT,
"plant_id" BIGINT,
"planning_method" TEXT,
"make_or_buy" TEXT,
"lead_time_days" TEXT,
"minimum_order_quantity" TEXT,
"safety_stock_quantity" TEXT,
"preferred_supplier_id" BIGINT,
"is_active" TEXT,
"created_at" TEXT,
"updated_at" TEXT
);

-- Schema: supplier

CREATE TABLE "supplier"."supplier_categories" (
"supplier_category_id" BIGINT PRIMARY KEY,
"category_code" TEXT,
"category_name" TEXT,
"parent_category_id" BIGINT,
"category_description" TEXT,
"is_active" TEXT,
"created_at" TEXT
);

CREATE TABLE "supplier"."suppliers" (
"supplier_id" BIGINT PRIMARY KEY,
"supplier_code" TEXT,
"supplier_name" TEXT,
"supplier_legal_name" TEXT,
"supplier_category_id" BIGINT,
"REFERENCES" TEXT,
"country_id" BIGINT,
"tax_registration_number" TEXT,
"registration_number" TEXT,
"supplier_type" TEXT,
"supplier_status" TEXT,
"risk_rating" TEXT,
"onboarding_date" TEXT,
"approval_date" TEXT,
"approved_by_employee_id" BIGINT,
"website_url" TEXT,
"created_at" TEXT,
"updated_at" TEXT
);

CREATE TABLE "supplier"."supplier_sites" (
"supplier_site_id" BIGINT PRIMARY KEY,
"supplier_id" BIGINT,
"site_code" TEXT,
"site_name" TEXT,
"location_id" BIGINT,
"address_line_1" TEXT,
"address_line_2" TEXT,
"city" TEXT,
"state_region" TEXT,
"postal_code" TEXT,
"country_id" BIGINT,
"site_type" TEXT,
"is_primary" TEXT,
"is_active" TEXT,
"created_at" TEXT
);

CREATE TABLE "supplier"."supplier_contacts" (
"supplier_contact_id" BIGINT PRIMARY KEY,
"supplier_id" BIGINT,
"supplier_site_id" BIGINT,
"first_name" TEXT,
"last_name" TEXT,
"job_title" TEXT,
"department_name" TEXT,
"email" TEXT,
"phone" TEXT,
"contact_role" TEXT,
"is_primary" TEXT,
"is_active" TEXT,
"created_at" TEXT
);

CREATE TABLE "supplier"."supplier_certifications" (
"supplier_certification_id" BIGINT PRIMARY KEY,
"supplier_id" BIGINT,
"certification_type" TEXT,
"certification_number" TEXT,
"issuing_body" TEXT,
"issue_date" TEXT,
"expiry_date" TEXT,
"certification_status" TEXT,
"document_reference" TEXT,
"verified_by_employee_id" BIGINT,
"verified_at" TEXT,
"created_at" TEXT
);

CREATE TABLE "supplier"."supplier_products" (
"supplier_product_id" BIGINT PRIMARY KEY,
"supplier_id" BIGINT,
"product_id" BIGINT,
"supplier_product_code" TEXT,
"supplier_product_description" TEXT,
"purchase_uom_id" BIGINT,
"minimum_order_quantity" TEXT,
"standard_lead_time_days" TEXT,
"last_quoted_price" TEXT,
"price_currency_id" BIGINT,
"valid_from" TEXT,
"valid_to" TEXT,
"is_preferred" TEXT,
"supplier_product_status" TEXT,
"created_at" TEXT,
"updated_at" TEXT
);

CREATE TABLE "supplier"."supplier_performance_reviews" (
"supplier_performance_review_id" BIGINT PRIMARY KEY,
"supplier_id" BIGINT,
"review_period_start" TEXT,
"review_period_end" TEXT,
"plant_id" BIGINT,
"quality_score" TEXT,
"delivery_score" TEXT,
"cost_score" TEXT,
"service_score" TEXT,
"overall_score" TEXT,
"review_status" TEXT,
"reviewed_by_employee_id" BIGINT,
"review_comments" TEXT,
"created_at" TEXT
);

CREATE TABLE "supplier"."supplier_risk_assessments" (
"supplier_risk_assessment_id" BIGINT PRIMARY KEY,
"supplier_id" BIGINT,
"assessment_date" TEXT,
"risk_category" TEXT,
"risk_level" TEXT,
"risk_score" TEXT,
"mitigation_action" TEXT,
"assessment_status" TEXT,
"assessed_by_employee_id" BIGINT,
"next_review_date" TEXT,
"created_at" TEXT
);

-- Schema: procurement

CREATE TABLE "procurement"."purchase_requisitions" (
"requisition_id" BIGINT PRIMARY KEY,
"requisition_number" TEXT,
"legal_entity_id" BIGINT,
"plant_id" BIGINT,
"requested_by_employee_id" BIGINT,
"requisition_date" TEXT,
"required_by_date" TEXT,
"requisition_status" TEXT,
"priority" TEXT,
"business_justification" TEXT,
"approved_by_employee_id" BIGINT,
"approved_at" TEXT,
"created_at" TEXT,
"updated_at" TEXT
);

CREATE TABLE "procurement"."purchase_requisition_lines" (
"requisition_line_id" BIGINT PRIMARY KEY,
"requisition_id" BIGINT,
"line_number" TEXT,
"product_id" BIGINT,
"requested_quantity" TEXT,
"requested_uom_id" BIGINT,
"estimated_unit_price" TEXT,
"estimated_currency_id" BIGINT,
"preferred_supplier_id" BIGINT,
"line_status" TEXT,
"created_at" TEXT
);

CREATE TABLE "procurement"."purchase_orders" (
"purchase_order_id" BIGINT PRIMARY KEY,
"po_number" TEXT,
"legal_entity_id" BIGINT,
"plant_id" BIGINT,
"supplier_id" BIGINT,
"supplier_site_id" BIGINT,
"order_date" TEXT,
"expected_delivery_date" TEXT,
"payment_terms" TEXT,
"incoterm_code" TEXT,
"order_currency_id" BIGINT,
"exchange_rate_to_functional" TEXT,
"po_status" TEXT,
"buyer_employee_id" BIGINT,
"approved_by_employee_id" BIGINT,
"approved_at" TEXT,
"source_requisition_id" BIGINT,
"header_notes" TEXT,
"created_at" TEXT,
"updated_at" TEXT,
"OR" TEXT
);

CREATE TABLE "procurement"."purchase_order_lines" (
"po_line_id" BIGINT PRIMARY KEY,
"purchase_order_id" BIGINT,
"line_number" TEXT,
"product_id" BIGINT,
"supplier_product_id" BIGINT,
"ordered_quantity" TEXT,
"order_uom_id" BIGINT,
"unit_price" TEXT,
"discount_percentage" TEXT,
"tax_percentage" TEXT,
"promised_delivery_date" TEXT,
"line_status" TEXT,
"created_at" TEXT
);

CREATE TABLE "procurement"."goods_receipts" (
"goods_receipt_id" BIGINT PRIMARY KEY,
"receipt_number" TEXT,
"purchase_order_id" BIGINT,
"plant_id" BIGINT,
"receipt_date" TEXT,
"received_by_employee_id" BIGINT,
"supplier_delivery_note" TEXT,
"receipt_status" TEXT,
"inspection_required" TEXT,
"receipt_notes" TEXT,
"created_at" TEXT
);

CREATE TABLE "procurement"."goods_receipt_lines" (
"goods_receipt_line_id" BIGINT PRIMARY KEY,
"goods_receipt_id" BIGINT,
"po_line_id" BIGINT,
"received_quantity" TEXT,
"accepted_quantity" TEXT,
"rejected_quantity" TEXT,
"receipt_uom_id" BIGINT,
"batch_lot_number" TEXT,
"expiry_date" TEXT,
"inspection_status" TEXT,
"created_at" TEXT
);

CREATE TABLE "procurement"."supplier_invoices" (
"supplier_invoice_id" BIGINT PRIMARY KEY,
"supplier_id" BIGINT,
"purchase_order_id" BIGINT,
"supplier_invoice_number" TEXT,
"invoice_date" TEXT,
"due_date" TEXT,
"invoice_currency_id" BIGINT,
"invoice_amount" TEXT,
"tax_amount" TEXT,
"invoice_status" TEXT,
"matched_by_employee_id" BIGINT,
"matched_at" TEXT,
"created_at" TEXT
);

CREATE TABLE "procurement"."supplier_invoice_lines" (
"supplier_invoice_line_id" BIGINT PRIMARY KEY,
"supplier_invoice_id" BIGINT,
"invoice_line_number" TEXT,
"po_line_id" BIGINT,
"product_id" BIGINT,
"invoiced_quantity" TEXT,
"invoice_uom_id" BIGINT,
"unit_price" TEXT,
"line_amount" TEXT,
"tax_amount" TEXT,
"created_at" TEXT
);

CREATE TABLE "procurement"."purchase_returns" (
"purchase_return_id" BIGINT PRIMARY KEY,
"return_number" TEXT,
"supplier_id" BIGINT,
"purchase_order_id" BIGINT,
"goods_receipt_id" BIGINT,
"return_date" TEXT,
"return_reason" TEXT,
"return_status" TEXT,
"initiated_by_employee_id" BIGINT,
"approved_by_employee_id" BIGINT,
"return_notes" TEXT,
"created_at" TEXT
);

CREATE TABLE "procurement"."purchase_return_lines" (
"purchase_return_line_id" BIGINT PRIMARY KEY,
"purchase_return_id" BIGINT,
"goods_receipt_line_id" BIGINT,
"po_line_id" BIGINT,
"product_id" BIGINT,
"return_quantity" TEXT,
"return_uom_id" BIGINT,
"estimated_unit_value" TEXT,
"created_at" TEXT
);

-- Schema: inventory

CREATE TABLE "inventory"."warehouses" (
"warehouse_id" BIGINT PRIMARY KEY,
"warehouse_code" TEXT,
"warehouse_name" TEXT,
"plant_id" BIGINT,
"location_id" BIGINT,
"warehouse_type" TEXT,
"warehouse_status" TEXT,
"is_quarantine_warehouse" TEXT,
"created_at" TEXT,
"updated_at" TEXT
);

CREATE TABLE "inventory"."storage_locations" (
"storage_location_id" BIGINT PRIMARY KEY,
"warehouse_id" BIGINT,
"location_code" TEXT,
"location_name" TEXT,
"zone_code" TEXT,
"aisle_code" TEXT,
"rack_code" TEXT,
"bin_code" TEXT,
"storage_location_type" TEXT,
"capacity_quantity" TEXT,
"capacity_uom_id" BIGINT,
"is_active" TEXT,
"created_at" TEXT
);

CREATE TABLE "inventory"."inventory_lots" (
"inventory_lot_id" BIGINT PRIMARY KEY,
"product_id" BIGINT,
"lot_number" TEXT,
"supplier_id" BIGINT,
"manufacture_date" TEXT,
"expiry_date" TEXT,
"quality_status" TEXT,
"created_at" TEXT
);

CREATE TABLE "inventory"."inventory_balances" (
"inventory_balance_id" BIGINT PRIMARY KEY,
"product_id" BIGINT,
"warehouse_id" BIGINT,
"storage_location_id" BIGINT,
"inventory_lot_id" BIGINT,
"on_hand_quantity" TEXT,
"reserved_quantity" TEXT,
"allocated_quantity" TEXT,
"damaged_quantity" TEXT,
"inventory_uom_id" BIGINT,
"last_counted_at" TEXT,
"updated_at" TEXT
);

CREATE TABLE "inventory"."inventory_transactions" (
"inventory_transaction_id" BIGINT PRIMARY KEY,
"transaction_number" TEXT,
"transaction_type" TEXT,
"transaction_date" TEXT,
"product_id" BIGINT,
"warehouse_id" BIGINT,
"storage_location_id" BIGINT,
"inventory_lot_id" BIGINT,
"quantity" TEXT,
"quantity_direction" TEXT,
"transaction_uom_id" BIGINT,
"unit_cost" TEXT,
"cost_currency_id" BIGINT,
"source_document_type" TEXT,
"source_document_id" BIGINT,
"source_document_line_id" BIGINT,
"performed_by_employee_id" BIGINT,
"transaction_reference" TEXT,
"created_at" TEXT
);

CREATE TABLE "inventory"."stock_transfers" (
"stock_transfer_id" BIGINT PRIMARY KEY,
"transfer_number" TEXT,
"transfer_date" TEXT,
"from_warehouse_id" BIGINT,
"to_warehouse_id" BIGINT,
"transfer_status" TEXT,
"requested_by_employee_id" BIGINT,
"approved_by_employee_id" BIGINT,
"dispatched_at" TEXT,
"received_at" TEXT,
"transfer_notes" TEXT,
"created_at" TEXT
);

CREATE TABLE "inventory"."stock_transfer_lines" (
"stock_transfer_line_id" BIGINT PRIMARY KEY,
"stock_transfer_id" BIGINT,
"line_number" TEXT,
"product_id" BIGINT,
"inventory_lot_id" BIGINT,
"from_storage_location_id" BIGINT,
"to_storage_location_id" BIGINT,
"transfer_quantity" TEXT,
"transfer_uom_id" BIGINT,
"received_quantity" TEXT,
"created_at" TEXT
);

CREATE TABLE "inventory"."stock_adjustments" (
"stock_adjustment_id" BIGINT PRIMARY KEY,
"adjustment_number" TEXT,
"adjustment_date" TEXT,
"warehouse_id" BIGINT,
"product_id" BIGINT,
"storage_location_id" BIGINT,
"inventory_lot_id" BIGINT,
"system_quantity" TEXT,
"counted_quantity" TEXT,
"adjustment_quantity" TEXT,
"adjustment_reason" TEXT,
"adjustment_status" TEXT,
"counted_by_employee_id" BIGINT,
"approved_by_employee_id" BIGINT,
"created_at" TEXT
);

CREATE TABLE "inventory"."inventory_reservations" (
"inventory_reservation_id" BIGINT PRIMARY KEY,
"reservation_number" TEXT,
"product_id" BIGINT,
"warehouse_id" BIGINT,
"storage_location_id" BIGINT,
"inventory_lot_id" BIGINT,
"reserved_quantity" TEXT,
"reservation_uom_id" BIGINT,
"source_document_type" TEXT,
"source_document_id" BIGINT,
"reservation_status" TEXT,
"reserved_at" TEXT,
"expires_at" TEXT,
"created_by_employee_id" BIGINT
);

CREATE TABLE "inventory"."cycle_count_headers" (
"cycle_count_id" BIGINT PRIMARY KEY,
"count_number" TEXT,
"warehouse_id" BIGINT,
"planned_count_date" TEXT,
"count_status" TEXT,
"count_type" TEXT,
"assigned_to_employee_id" BIGINT,
"approved_by_employee_id" BIGINT,
"completed_at" TEXT,
"created_at" TEXT
);

CREATE TABLE "inventory"."cycle_count_lines" (
"cycle_count_line_id" BIGINT PRIMARY KEY,
"cycle_count_id" BIGINT,
"product_id" BIGINT,
"storage_location_id" BIGINT,
"inventory_lot_id" BIGINT,
"system_quantity" TEXT,
"counted_quantity" TEXT,
"variance_quantity" TEXT,
"count_status" TEXT,
"counted_by_employee_id" BIGINT,
"counted_at" TEXT,
"created_at" TEXT
);

-- Schema: manufacturing

CREATE TABLE "manufacturing"."work_centres" (
"work_centre_id" BIGINT PRIMARY KEY,
"work_centre_code" TEXT,
"work_centre_name" TEXT,
"plant_id" BIGINT,
"work_centre_type" TEXT,
"capacity_uom_id" BIGINT,
"standard_capacity_per_day" TEXT,
"shift_count" TEXT,
"is_active" TEXT,
"created_at" TEXT
);

CREATE TABLE "manufacturing"."machines" (
"machine_id" BIGINT PRIMARY KEY,
"machine_code" TEXT,
"machine_name" TEXT,
"work_centre_id" BIGINT,
"manufacturer" TEXT,
"model_number" TEXT,
"commissioned_date" TEXT,
"rated_capacity_per_hour" TEXT,
"capacity_uom_id" BIGINT,
"machine_status" TEXT,
"created_at" TEXT
);

CREATE TABLE "manufacturing"."production_routings" (
"routing_id" BIGINT PRIMARY KEY,
"routing_code" TEXT,
"product_id" BIGINT,
"revision_id" BIGINT,
"plant_id" BIGINT,
"routing_version" TEXT,
"effective_from" TEXT,
"effective_to" TEXT,
"is_default" TEXT,
"routing_status" TEXT,
"created_at" TEXT
);

CREATE TABLE "manufacturing"."routing_operations" (
"routing_operation_id" BIGINT PRIMARY KEY,
"routing_id" BIGINT,
"operation_number" TEXT,
"operation_name" TEXT,
"work_centre_id" BIGINT,
"setup_time_minutes" TEXT,
"run_time_minutes_per_unit" TEXT,
"queue_time_minutes" TEXT,
"is_subcontracted" TEXT,
"created_at" TEXT
);

CREATE TABLE "manufacturing"."production_orders" (
"production_order_id" BIGINT PRIMARY KEY,
"production_order_number" TEXT,
"product_id" BIGINT,
"revision_id" BIGINT,
"plant_id" BIGINT,
"routing_id" BIGINT,
"output_warehouse_id" BIGINT,
"planned_quantity" TEXT,
"released_quantity" TEXT,
"planned_start_at" TEXT,
"planned_end_at" TEXT,
"actual_start_at" TEXT,
"actual_end_at" TEXT,
"order_status" TEXT,
"priority" TEXT,
"created_by_employee_id" BIGINT,
"created_at" TEXT
);

CREATE TABLE "manufacturing"."production_order_operations" (
"production_order_operation_id" BIGINT PRIMARY KEY,
"production_order_id" BIGINT,
"routing_operation_id" BIGINT,
"operation_number" TEXT,
"work_centre_id" BIGINT,
"machine_id" BIGINT,
"assigned_employee_id" BIGINT,
"planned_start_at" TEXT,
"planned_end_at" TEXT,
"actual_start_at" TEXT,
"actual_end_at" TEXT,
"setup_minutes_actual" TEXT,
"run_minutes_actual" TEXT,
"operation_status" TEXT
);

CREATE TABLE "manufacturing"."material_consumption" (
"material_consumption_id" BIGINT PRIMARY KEY,
"production_order_id" BIGINT,
"production_order_operation_id" BIGINT,
"component_product_id" BIGINT,
"warehouse_id" BIGINT,
"lot_id" BIGINT,
"inventory_transaction_id" BIGINT,
"consumption_timestamp" TEXT,
"quantity_consumed" TEXT,
"uom_id" BIGINT,
"unit_cost" TEXT,
"currency_id" BIGINT,
"consumption_type" TEXT,
"created_at" TEXT
);

CREATE TABLE "manufacturing"."production_outputs" (
"production_output_id" BIGINT PRIMARY KEY,
"production_order_id" BIGINT,
"production_order_operation_id" BIGINT,
"product_id" BIGINT,
"warehouse_id" BIGINT,
"lot_id" BIGINT,
"inventory_transaction_id" BIGINT,
"reported_at" TEXT,
"good_quantity" TEXT,
"rejected_quantity" TEXT,
"byproduct_quantity" TEXT,
"uom_id" BIGINT,
"output_type" TEXT,
"created_at" TEXT
);

CREATE TABLE "manufacturing"."downtime_events" (
"downtime_event_id" BIGINT PRIMARY KEY,
"machine_id" BIGINT,
"work_centre_id" BIGINT,
"production_order_id" BIGINT,
"production_order_operation_id" BIGINT,
"downtime_start_at" TEXT,
"downtime_end_at" TEXT,
"downtime_category" TEXT,
"reason_code" TEXT,
"downtime_minutes" TEXT,
"is_planned" TEXT,
"comments" TEXT,
"reported_by_employee_id" BIGINT,
"created_at" TEXT
);

CREATE TABLE "manufacturing"."quality_inspections" (
"quality_inspection_id" BIGINT PRIMARY KEY,
"production_order_id" BIGINT,
"production_order_operation_id" BIGINT,
"product_id" BIGINT,
"lot_id" BIGINT,
"inspector_employee_id" BIGINT,
"inspection_timestamp" TEXT,
"inspection_stage" TEXT,
"sample_size" TEXT,
"accepted_quantity" TEXT,
"rejected_quantity" TEXT,
"defect_count" TEXT,
"inspection_result" TEXT,
"defect_code" TEXT,
"remarks" TEXT,
"created_at" TEXT
);

CREATE TABLE "manufacturing"."scrap_rework" (
"scrap_rework_id" BIGINT PRIMARY KEY,
"production_order_id" BIGINT,
"production_order_operation_id" BIGINT,
"product_id" BIGINT,
"lot_id" BIGINT,
"recorded_at" TEXT,
"quantity" TEXT,
"uom_id" BIGINT,
"disposition_type" TEXT,
"reason_code" TEXT,
"estimated_cost" TEXT,
"currency_id" BIGINT,
"approved_by_employee_id" BIGINT,
"comments" TEXT,
"created_at" TEXT
);

-- Schema: quality

CREATE TABLE "quality"."inspection_plans" (
"inspection_plan_id" BIGINT PRIMARY KEY,
"inspection_plan_code" TEXT,
"plan_name" TEXT,
"product_id" BIGINT,
"product_category_id" BIGINT,
"supplier_id" BIGINT,
"plant_id" BIGINT,
"inspection_stage" TEXT,
"sampling_method" TEXT,
"aql_level" TEXT,
"effective_from" TEXT,
"effective_to" TEXT,
"plan_status" TEXT,
"created_at" TEXT
);

CREATE TABLE "quality"."inspection_characteristics" (
"inspection_characteristic_id" BIGINT PRIMARY KEY,
"inspection_plan_id" BIGINT,
"characteristic_code" TEXT,
"characteristic_name" TEXT,
"measurement_type" TEXT,
"uom_id" BIGINT,
"lower_spec_limit" TEXT,
"target_value" TEXT,
"upper_spec_limit" TEXT,
"attribute_pass_criteria" TEXT,
"is_critical" TEXT,
"sequence_number" TEXT,
"created_at" TEXT
);

CREATE TABLE "quality"."inspection_lots" (
"inspection_lot_id" BIGINT PRIMARY KEY,
"inspection_lot_number" TEXT,
"inspection_plan_id" BIGINT,
"source_type" TEXT,
"source_document_id" BIGINT,
"source_line_id" BIGINT,
"product_id" BIGINT,
"supplier_id" BIGINT,
"plant_id" BIGINT,
"lot_id" BIGINT,
"quantity_to_inspect" TEXT,
"uom_id" BIGINT,
"created_at" TEXT,
"inspection_lot_status" TEXT
);

CREATE TABLE "quality"."inspection_results" (
"inspection_result_id" BIGINT PRIMARY KEY,
"inspection_lot_id" BIGINT,
"inspection_characteristic_id" BIGINT,
"sample_number" TEXT,
"measured_value" TEXT,
"attribute_result" TEXT,
"is_within_spec" TEXT,
"defect_code" TEXT,
"inspected_by_employee_id" BIGINT,
"inspected_at" TEXT,
"remarks" TEXT
);

CREATE TABLE "quality"."quality_nonconformances" (
"nonconformance_id" BIGINT PRIMARY KEY,
"nonconformance_number" TEXT,
"inspection_lot_id" BIGINT,
"inspection_result_id" BIGINT,
"production_order_id" BIGINT,
"product_id" BIGINT,
"supplier_id" BIGINT,
"plant_id" BIGINT,
"lot_id" BIGINT,
"nonconformance_source" TEXT,
"severity" TEXT,
"detected_at" TEXT,
"quantity_affected" TEXT,
"uom_id" BIGINT,
"description" TEXT,
"nonconformance_status" TEXT,
"created_at" TEXT
);

CREATE TABLE "quality"."quality_dispositions" (
"quality_disposition_id" BIGINT PRIMARY KEY,
"nonconformance_id" BIGINT,
"disposition_date" TEXT,
"disposition_type" TEXT,
"disposition_quantity" TEXT,
"uom_id" BIGINT,
"approved_by_employee_id" BIGINT,
"estimated_cost" TEXT,
"currency_id" BIGINT,
"comments" TEXT,
"created_at" TEXT
);

CREATE TABLE "quality"."corrective_actions" (
"corrective_action_id" BIGINT PRIMARY KEY,
"action_number" TEXT,
"nonconformance_id" BIGINT,
"action_type" TEXT,
"problem_statement" TEXT,
"root_cause_category" TEXT,
"root_cause_detail" TEXT,
"action_owner_employee_id" BIGINT,
"opened_at" TEXT,
"due_at" TEXT,
"completed_at" TEXT,
"effectiveness_due_at" TEXT,
"effectiveness_result" TEXT,
"action_status" TEXT,
"created_at" TEXT
);

CREATE TABLE "quality"."customer_complaints" (
"customer_complaint_id" BIGINT PRIMARY KEY,
"complaint_number" TEXT,
"customer_id" BIGINT,
"dealer_id" BIGINT,
"product_id" BIGINT,
"product_serial_number" TEXT,
"lot_id" BIGINT,
"sales_order_id" BIGINT,
"reported_at" TEXT,
"failure_date" TEXT,
"complaint_category" TEXT,
"severity" TEXT,
"description" TEXT,
"warranty_claim" TEXT,
"complaint_status" TEXT,
"resolved_at" TEXT,
"created_at" TEXT
);

CREATE TABLE "quality"."complaint_resolutions" (
"complaint_resolution_id" BIGINT PRIMARY KEY,
"customer_complaint_id" BIGINT,
"resolution_date" TEXT,
"resolution_type" TEXT,
"resolution_cost" TEXT,
"currency_id" BIGINT,
"responsible_employee_id" BIGINT,
"customer_satisfaction_score" TEXT,
"resolution_notes" TEXT,
"created_at" TEXT
);

CREATE TABLE "quality"."quality_audits" (
"quality_audit_id" BIGINT PRIMARY KEY,
"audit_number" TEXT,
"audit_type" TEXT,
"plant_id" BIGINT,
"supplier_id" BIGINT,
"audit_lead_employee_id" BIGINT,
"planned_start_date" TEXT,
"actual_start_date" TEXT,
"actual_end_date" TEXT,
"audit_score" TEXT,
"findings_count" TEXT,
"major_findings_count" TEXT,
"audit_status" TEXT,
"created_at" TEXT
);

CREATE TABLE "quality"."quality_audit_findings" (
"audit_finding_id" BIGINT PRIMARY KEY,
"quality_audit_id" BIGINT,
"finding_number" TEXT,
"finding_category" TEXT,
"severity" TEXT,
"finding_description" TEXT,
"corrective_action_id" BIGINT,
"due_date" TEXT,
"finding_status" TEXT,
"created_at" TEXT
);

-- Schema: sales

CREATE TABLE "sales"."customers" (
"customer_id" BIGINT PRIMARY KEY,
"customer_code" TEXT,
"customer_name" TEXT,
"customer_type" TEXT,
"country_id" BIGINT,
"billing_city" TEXT,
"billing_postal_code" TEXT,
"default_currency_id" BIGINT,
"credit_limit" TEXT,
"payment_terms_days" TEXT,
"customer_status" TEXT,
"created_at" TEXT
);

CREATE TABLE "sales"."customer_sites" (
"customer_site_id" BIGINT PRIMARY KEY,
"customer_id" BIGINT,
"site_code" TEXT,
"site_name" TEXT,
"site_type" TEXT,
"address_line_1" TEXT,
"address_line_2" TEXT,
"city" TEXT,
"state_region" TEXT,
"postal_code" TEXT,
"country_id" BIGINT,
"is_default" TEXT,
"is_active" TEXT,
"created_at" TEXT
);

CREATE TABLE "sales"."customer_contacts" (
"customer_contact_id" BIGINT PRIMARY KEY,
"customer_id" BIGINT,
"customer_site_id" BIGINT,
"first_name" TEXT,
"last_name" TEXT,
"job_title" TEXT,
"email" TEXT,
"phone" TEXT,
"contact_role" TEXT,
"is_primary" TEXT,
"is_active" TEXT,
"created_at" TEXT
);

CREATE TABLE "sales"."dealers" (
"dealer_id" BIGINT PRIMARY KEY,
"dealer_code" TEXT,
"dealer_name" TEXT,
"parent_dealer_id" BIGINT,
"customer_id" BIGINT,
"country_id" BIGINT,
"territory_code" TEXT,
"dealer_tier" TEXT,
"appointment_date" TEXT,
"dealer_status" TEXT,
"created_at" TEXT
);

CREATE TABLE "sales"."sales_representatives" (
"sales_representative_id" BIGINT PRIMARY KEY,
"employee_id" BIGINT,
"representative_code" TEXT,
"representative_name" TEXT,
"manager_representative_id" BIGINT,
"territory_code" TEXT,
"commission_plan_code" TEXT,
"is_active" TEXT,
"created_at" TEXT
);

CREATE TABLE "sales"."sales_quotations" (
"quotation_id" BIGINT PRIMARY KEY,
"quotation_number" TEXT,
"customer_id" BIGINT,
"customer_site_id" BIGINT,
"dealer_id" BIGINT,
"sales_representative_id" BIGINT,
"legal_entity_id" BIGINT,
"quotation_date" TEXT,
"valid_until_date" TEXT,
"currency_id" BIGINT,
"exchange_rate" TEXT,
"quotation_status" TEXT,
"subtotal_amount" TEXT,
"discount_amount" TEXT,
"tax_amount" TEXT,
"total_amount" TEXT,
"created_at" TEXT
);

CREATE TABLE "sales"."sales_quotation_lines" (
"quotation_line_id" BIGINT PRIMARY KEY,
"quotation_id" BIGINT,
"line_number" TEXT,
"product_id" BIGINT,
"quoted_quantity" TEXT,
"uom_id" BIGINT,
"unit_price" TEXT,
"discount_percent" TEXT,
"tax_percent" TEXT,
"line_total" TEXT,
"requested_delivery_date" TEXT
);

CREATE TABLE "sales"."sales_orders" (
"sales_order_id" BIGINT PRIMARY KEY,
"sales_order_number" TEXT,
"customer_id" BIGINT,
"customer_site_id" BIGINT,
"dealer_id" BIGINT,
"quotation_id" BIGINT,
"sales_representative_id" BIGINT,
"legal_entity_id" BIGINT,
"order_date" TEXT,
"requested_delivery_date" TEXT,
"promised_delivery_date" TEXT,
"currency_id" BIGINT,
"exchange_rate" TEXT,
"order_status" TEXT,
"subtotal_amount" TEXT,
"discount_amount" TEXT,
"tax_amount" TEXT,
"freight_amount" TEXT,
"total_amount" TEXT,
"created_at" TEXT
);

CREATE TABLE "sales"."sales_order_lines" (
"sales_order_line_id" BIGINT PRIMARY KEY,
"sales_order_id" BIGINT,
"line_number" TEXT,
"product_id" BIGINT,
"product_revision_id" BIGINT,
"ordered_quantity" TEXT,
"uom_id" BIGINT,
"unit_price" TEXT,
"discount_percent" TEXT,
"tax_percent" TEXT,
"line_total" TEXT,
"requested_delivery_date" TEXT,
"promised_delivery_date" TEXT,
"line_status" TEXT
);

CREATE TABLE "sales"."shipments" (
"shipment_id" BIGINT PRIMARY KEY,
"shipment_number" TEXT,
"sales_order_id" BIGINT,
"customer_id" BIGINT,
"customer_site_id" BIGINT,
"warehouse_id" BIGINT,
"legal_entity_id" BIGINT,
"shipment_date" TEXT,
"expected_delivery_date" TEXT,
"actual_delivery_date" TEXT,
"carrier_name" TEXT,
"tracking_number" TEXT,
"shipment_status" TEXT,
"freight_cost" TEXT,
"freight_currency_id" BIGINT,
"created_at" TEXT
);

CREATE TABLE "sales"."shipment_lines" (
"shipment_line_id" BIGINT PRIMARY KEY,
"shipment_id" BIGINT,
"sales_order_line_id" BIGINT,
"product_id" BIGINT,
"lot_id" BIGINT,
"shipped_quantity" TEXT,
"uom_id" BIGINT,
"unit_price" TEXT,
"line_amount" TEXT
);

CREATE TABLE "sales"."sales_invoices" (
"sales_invoice_id" BIGINT PRIMARY KEY,
"invoice_number" TEXT,
"customer_id" BIGINT,
"customer_site_id" BIGINT,
"sales_order_id" BIGINT,
"shipment_id" BIGINT,
"legal_entity_id" BIGINT,
"invoice_date" TEXT,
"due_date" TEXT,
"currency_id" BIGINT,
"exchange_rate" TEXT,
"subtotal_amount" TEXT,
"tax_amount" TEXT,
"total_amount" TEXT,
"invoice_status" TEXT,
"created_at" TEXT
);

CREATE TABLE "sales"."sales_invoice_lines" (
"sales_invoice_line_id" BIGINT PRIMARY KEY,
"sales_invoice_id" BIGINT,
"sales_order_line_id" BIGINT,
"shipment_line_id" BIGINT,
"product_id" BIGINT,
"invoiced_quantity" TEXT,
"uom_id" BIGINT,
"unit_price" TEXT,
"line_amount" TEXT
);

CREATE TABLE "sales"."customer_payments" (
"customer_payment_id" BIGINT PRIMARY KEY,
"payment_reference" TEXT,
"customer_id" BIGINT,
"legal_entity_id" BIGINT,
"payment_date" TEXT,
"currency_id" BIGINT,
"exchange_rate" TEXT,
"payment_amount" TEXT,
"payment_method" TEXT,
"bank_reference" TEXT,
"payment_status" TEXT,
"created_at" TEXT
);

CREATE TABLE "sales"."payment_allocations" (
"payment_allocation_id" BIGINT PRIMARY KEY,
"customer_payment_id" BIGINT,
"sales_invoice_id" BIGINT,
"allocated_amount" TEXT,
"allocation_date" TEXT,
"created_at" TEXT
);

CREATE TABLE "sales"."sales_returns" (
"sales_return_id" BIGINT PRIMARY KEY,
"return_number" TEXT,
"customer_id" BIGINT,
"sales_order_id" BIGINT,
"sales_invoice_id" BIGINT,
"shipment_id" BIGINT,
"return_date" TEXT,
"return_reason" TEXT,
"return_status" TEXT,
"created_at" TEXT
);

CREATE TABLE "sales"."sales_return_lines" (
"sales_return_line_id" BIGINT PRIMARY KEY,
"sales_return_id" BIGINT,
"sales_order_line_id" BIGINT,
"product_id" BIGINT,
"lot_id" BIGINT,
"returned_quantity" TEXT,
"uom_id" BIGINT,
"unit_credit_amount" TEXT,
"return_disposition" TEXT
);

CREATE TABLE "sales"."dealer_targets" (
"dealer_target_id" BIGINT PRIMARY KEY,
"dealer_id" BIGINT,
"target_period_start" TEXT,
"target_period_end" TEXT,
"product_id" BIGINT,
"target_quantity" TEXT,
"target_revenue" TEXT,
"currency_id" BIGINT,
"created_at" TEXT
);

CREATE TABLE "sales"."dealer_commissions" (
"dealer_commission_id" BIGINT PRIMARY KEY,
"dealer_id" BIGINT,
"sales_order_id" BIGINT,
"sales_invoice_id" BIGINT,
"commission_period_start" TEXT,
"commission_period_end" TEXT,
"commission_base_amount" TEXT,
"commission_rate_percent" TEXT,
"commission_amount" TEXT,
"currency_id" BIGINT,
"commission_status" TEXT,
"created_at" TEXT
);

-- Schema: finance

CREATE TABLE "finance"."chart_of_accounts" (
"account_id" BIGINT PRIMARY KEY,
"account_code" TEXT,
"account_name" TEXT,
"account_type" TEXT,
"account_subtype" TEXT,
"parent_account_id" BIGINT,
"normal_balance" TEXT,
"is_control_account" TEXT,
"is_active" TEXT,
"created_at" TEXT
);

CREATE TABLE "finance"."cost_centres" (
"cost_centre_id" BIGINT PRIMARY KEY,
"cost_centre_code" TEXT,
"cost_centre_name" TEXT,
"legal_entity_id" BIGINT,
"plant_id" BIGINT,
"department_code" TEXT,
"manager_employee_id" BIGINT,
"is_active" TEXT,
"created_at" TEXT
);

CREATE TABLE "finance"."fiscal_periods" (
"fiscal_period_id" BIGINT PRIMARY KEY,
"legal_entity_id" BIGINT,
"fiscal_year" TEXT,
"period_number" TEXT,
"period_name" TEXT,
"period_start_date" TEXT,
"period_end_date" TEXT,
"period_status" TEXT,
"created_at" TEXT
);

CREATE TABLE "finance"."journal_entries" (
"journal_entry_id" BIGINT PRIMARY KEY,
"journal_number" TEXT,
"legal_entity_id" BIGINT,
"fiscal_period_id" BIGINT,
"journal_date" TEXT,
"posting_date" TEXT,
"journal_source" TEXT,
"source_document_type" TEXT,
"source_document_id" BIGINT,
"journal_description" TEXT,
"journal_status" TEXT,
"created_by_employee_id" BIGINT,
"created_at" TEXT
);

CREATE TABLE "finance"."journal_lines" (
"journal_line_id" BIGINT PRIMARY KEY,
"journal_entry_id" BIGINT,
"line_number" TEXT,
"account_id" BIGINT,
"cost_centre_id" BIGINT,
"debit_amount" TEXT,
"credit_amount" TEXT,
"currency_id" BIGINT,
"exchange_rate" TEXT,
"functional_debit_amount" TEXT,
"functional_credit_amount" TEXT,
"line_description" TEXT
);

CREATE TABLE "finance"."budgets" (
"budget_id" BIGINT PRIMARY KEY,
"budget_code" TEXT,
"legal_entity_id" BIGINT,
"fiscal_year" TEXT,
"budget_version" TEXT,
"budget_status" TEXT,
"created_by_employee_id" BIGINT,
"created_at" TEXT
);

CREATE TABLE "finance"."budget_lines" (
"budget_line_id" BIGINT PRIMARY KEY,
"budget_id" BIGINT,
"fiscal_period_id" BIGINT,
"account_id" BIGINT,
"cost_centre_id" BIGINT,
"budget_amount" TEXT,
"currency_id" BIGINT,
"created_at" TEXT
);

CREATE TABLE "finance"."customer_invoices" (
"ar_invoice_id" BIGINT PRIMARY KEY,
"sales_invoice_id" BIGINT,
"customer_id" BIGINT,
"legal_entity_id" BIGINT,
"invoice_number" TEXT,
"invoice_date" TEXT,
"due_date" TEXT,
"currency_id" BIGINT,
"exchange_rate" TEXT,
"invoice_amount" TEXT,
"open_amount" TEXT,
"ar_status" TEXT,
"created_at" TEXT
);

CREATE TABLE "finance"."customer_receipts" (
"ar_receipt_id" BIGINT PRIMARY KEY,
"customer_payment_id" BIGINT,
"customer_id" BIGINT,
"legal_entity_id" BIGINT,
"receipt_reference" TEXT,
"receipt_date" TEXT,
"currency_id" BIGINT,
"exchange_rate" TEXT,
"receipt_amount" TEXT,
"receipt_status" TEXT,
"created_at" TEXT
);

CREATE TABLE "finance"."receipt_allocations" (
"receipt_allocation_id" BIGINT PRIMARY KEY,
"ar_receipt_id" BIGINT,
"ar_invoice_id" BIGINT,
"allocated_amount" TEXT,
"allocation_date" TEXT,
"created_at" TEXT
);

CREATE TABLE "finance"."supplier_bills" (
"ap_bill_id" BIGINT PRIMARY KEY,
"supplier_invoice_id" BIGINT,
"supplier_id" BIGINT,
"legal_entity_id" BIGINT,
"bill_number" TEXT,
"bill_date" TEXT,
"due_date" TEXT,
"currency_id" BIGINT,
"exchange_rate" TEXT,
"bill_amount" TEXT,
"open_amount" TEXT,
"ap_status" TEXT,
"created_at" TEXT
);

CREATE TABLE "finance"."supplier_payments" (
"supplier_payment_id" BIGINT PRIMARY KEY,
"supplier_id" BIGINT,
"legal_entity_id" BIGINT,
"payment_reference" TEXT,
"payment_date" TEXT,
"currency_id" BIGINT,
"exchange_rate" TEXT,
"payment_amount" TEXT,
"payment_status" TEXT,
"bank_reference" TEXT,
"created_at" TEXT
);

CREATE TABLE "finance"."supplier_payment_allocations" (
"supplier_payment_allocation_id" BIGINT PRIMARY KEY,
"supplier_payment_id" BIGINT,
"ap_bill_id" BIGINT,
"allocated_amount" TEXT,
"allocation_date" TEXT,
"created_at" TEXT
);

CREATE TABLE "finance"."expenses" (
"expense_id" BIGINT PRIMARY KEY,
"expense_reference" TEXT,
"legal_entity_id" BIGINT,
"cost_centre_id" BIGINT,
"account_id" BIGINT,
"employee_id" BIGINT,
"expense_date" TEXT,
"posting_date" TEXT,
"expense_category" TEXT,
"description" TEXT,
"currency_id" BIGINT,
"exchange_rate" TEXT,
"expense_amount" TEXT,
"expense_status" TEXT,
"created_at" TEXT
);

CREATE TABLE "finance"."fixed_assets" (
"fixed_asset_id" BIGINT PRIMARY KEY,
"asset_number" TEXT,
"asset_name" TEXT,
"legal_entity_id" BIGINT,
"plant_id" BIGINT,
"asset_account_id" BIGINT,
"accumulated_depreciation_account_id" BIGINT,
"depreciation_expense_account_id" BIGINT,
"acquisition_date" TEXT,
"capitalisation_date" TEXT,
"acquisition_cost" TEXT,
"residual_value" TEXT,
"useful_life_months" TEXT,
"depreciation_method" TEXT,
"asset_status" TEXT,
"created_at" TEXT
);

CREATE TABLE "finance"."asset_depreciation" (
"asset_depreciation_id" BIGINT PRIMARY KEY,
"fixed_asset_id" BIGINT,
"fiscal_period_id" BIGINT,
"depreciation_date" TEXT,
"depreciation_amount" TEXT,
"accumulated_depreciation" TEXT,
"journal_entry_id" BIGINT,
"created_at" TEXT
);

CREATE TABLE "finance"."tax_transactions" (
"tax_transaction_id" BIGINT PRIMARY KEY,
"legal_entity_id" BIGINT,
"fiscal_period_id" BIGINT,
"transaction_date" TEXT,
"source_document_type" TEXT,
"source_document_id" BIGINT,
"tax_type" TEXT,
"tax_code" TEXT,
"taxable_amount" TEXT,
"tax_rate_percent" TEXT,
"tax_amount" TEXT,
"currency_id" BIGINT,
"created_at" TEXT
);

CREATE TABLE "finance"."bank_accounts" (
"bank_account_id" BIGINT PRIMARY KEY,
"legal_entity_id" BIGINT,
"bank_name" TEXT,
"account_name" TEXT,
"account_reference_masked" TEXT,
"currency_id" BIGINT,
"country_id" BIGINT,
"account_type" TEXT,
"is_active" TEXT,
"created_at" TEXT
);

CREATE TABLE "finance"."bank_transactions" (
"bank_transaction_id" BIGINT PRIMARY KEY,
"bank_account_id" BIGINT,
"statement_reference" TEXT,
"transaction_date" TEXT,
"value_date" TEXT,
"transaction_type" TEXT,
"description" TEXT,
"debit_amount" TEXT,
"credit_amount" TEXT,
"currency_id" BIGINT,
"matched_status" TEXT,
"created_at" TEXT
);

CREATE TABLE "finance"."bank_reconciliations" (
"bank_reconciliation_id" BIGINT PRIMARY KEY,
"bank_transaction_id" BIGINT,
"journal_entry_id" BIGINT,
"ar_receipt_id" BIGINT,
"supplier_payment_id" BIGINT,
"matched_amount" TEXT,
"reconciliation_date" TEXT,
"reconciliation_status" TEXT,
"match_method" TEXT,
"created_at" TEXT
);

-- 3. Load CSV data (psql client-side copy)

-- Schema: master_data
\copy "master_data"."countries" FROM 'CSV/master_data.countries.csv' WITH (FORMAT csv, HEADER true);
\copy "master_data"."currencies" FROM 'CSV/master_data.currencies.csv' WITH (FORMAT csv, HEADER true);
\copy "master_data"."units_of_measure" FROM 'CSV/master_data.units_of_measure.csv' WITH (FORMAT csv, HEADER true);
\copy "master_data"."calendar" FROM 'CSV/master_data.calendar.csv' WITH (FORMAT csv, HEADER true);
\copy "master_data"."locations" FROM 'CSV/master_data.locations.csv' WITH (FORMAT csv, HEADER true);
\copy "master_data"."exchange_rates" FROM 'CSV/master_data.exchange_rates.csv' WITH (FORMAT csv, HEADER true);

-- Schema: organization
\copy "organization"."legal_entities" FROM 'CSV/organization.legal_entities.csv' WITH (FORMAT csv, HEADER true);
\copy "organization"."plants" FROM 'CSV/organization.plants.csv' WITH (FORMAT csv, HEADER true);
\copy "organization"."departments" FROM 'CSV/organization.departments.csv' WITH (FORMAT csv, HEADER true);
\copy "organization"."employees" FROM 'CSV/organization.employees.csv' WITH (FORMAT csv, HEADER true);
\copy "organization"."shifts" FROM 'CSV/organization.shifts.csv' WITH (FORMAT csv, HEADER true);
\copy "organization"."employee_shift_assignments" FROM 'CSV/organization.employee_shift_assignments.csv' WITH (FORMAT csv, HEADER true);
\copy "organization"."employee_attendance" FROM 'CSV/organization.employee_attendance.csv' WITH (FORMAT csv, HEADER true);

-- Schema: product
\copy "product"."product_categories" FROM 'CSV/product.product_categories.csv' WITH (FORMAT csv, HEADER true);
\copy "product"."product_families" FROM 'CSV/product.product_families.csv' WITH (FORMAT csv, HEADER true);
\copy "product"."products" FROM 'CSV/product.products.csv' WITH (FORMAT csv, HEADER true);
\copy "product"."product_revisions" FROM 'CSV/product.product_revisions.csv' WITH (FORMAT csv, HEADER true);
\copy "product"."product_attributes" FROM 'CSV/product.product_attributes.csv' WITH (FORMAT csv, HEADER true);
\copy "product"."product_attribute_values" FROM 'CSV/product.product_attribute_values.csv' WITH (FORMAT csv, HEADER true);
\copy "product"."bills_of_materials" FROM 'CSV/product.bills_of_materials.csv' WITH (FORMAT csv, HEADER true);
\copy "product"."bom_components" FROM 'CSV/product.bom_components.csv' WITH (FORMAT csv, HEADER true);
\copy "product"."product_plant_settings" FROM 'CSV/product.product_plant_settings.csv' WITH (FORMAT csv, HEADER true);

-- Schema: supplier
\copy "supplier"."supplier_categories" FROM 'CSV/supplier.supplier_categories.csv' WITH (FORMAT csv, HEADER true);
\copy "supplier"."suppliers" FROM 'CSV/supplier.suppliers.csv' WITH (FORMAT csv, HEADER true);
\copy "supplier"."supplier_sites" FROM 'CSV/supplier.supplier_sites.csv' WITH (FORMAT csv, HEADER true);
\copy "supplier"."supplier_contacts" FROM 'CSV/supplier.supplier_contacts.csv' WITH (FORMAT csv, HEADER true);
\copy "supplier"."supplier_certifications" FROM 'CSV/supplier.supplier_certifications.csv' WITH (FORMAT csv, HEADER true);
\copy "supplier"."supplier_products" FROM 'CSV/supplier.supplier_products.csv' WITH (FORMAT csv, HEADER true);
\copy "supplier"."supplier_performance_reviews" FROM 'CSV/supplier.supplier_performance_reviews.csv' WITH (FORMAT csv, HEADER true);
\copy "supplier"."supplier_risk_assessments" FROM 'CSV/supplier.supplier_risk_assessments.csv' WITH (FORMAT csv, HEADER true);

-- Schema: procurement
\copy "procurement"."purchase_requisitions" FROM 'CSV/procurement.purchase_requisitions.csv' WITH (FORMAT csv, HEADER true);
\copy "procurement"."purchase_requisition_lines" FROM 'CSV/procurement.purchase_requisition_lines.csv' WITH (FORMAT csv, HEADER true);
\copy "procurement"."purchase_orders" FROM 'CSV/procurement.purchase_orders.csv' WITH (FORMAT csv, HEADER true);
\copy "procurement"."purchase_order_lines" FROM 'CSV/procurement.purchase_order_lines.csv' WITH (FORMAT csv, HEADER true);
\copy "procurement"."goods_receipts" FROM 'CSV/procurement.goods_receipts.csv' WITH (FORMAT csv, HEADER true);
\copy "procurement"."goods_receipt_lines" FROM 'CSV/procurement.goods_receipt_lines.csv' WITH (FORMAT csv, HEADER true);
\copy "procurement"."supplier_invoices" FROM 'CSV/procurement.supplier_invoices.csv' WITH (FORMAT csv, HEADER true);
\copy "procurement"."supplier_invoice_lines" FROM 'CSV/procurement.supplier_invoice_lines.csv' WITH (FORMAT csv, HEADER true);
\copy "procurement"."purchase_returns" FROM 'CSV/procurement.purchase_returns.csv' WITH (FORMAT csv, HEADER true);
\copy "procurement"."purchase_return_lines" FROM 'CSV/procurement.purchase_return_lines.csv' WITH (FORMAT csv, HEADER true);

-- Schema: inventory
\copy "inventory"."warehouses" FROM 'CSV/inventory.warehouses.csv' WITH (FORMAT csv, HEADER true);
\copy "inventory"."storage_locations" FROM 'CSV/inventory.storage_locations.csv' WITH (FORMAT csv, HEADER true);
\copy "inventory"."inventory_lots" FROM 'CSV/inventory.inventory_lots.csv' WITH (FORMAT csv, HEADER true);
\copy "inventory"."inventory_balances" FROM 'CSV/inventory.inventory_balances.csv' WITH (FORMAT csv, HEADER true);
\copy "inventory"."inventory_transactions" FROM 'CSV/inventory.inventory_transactions.csv' WITH (FORMAT csv, HEADER true);
\copy "inventory"."stock_transfers" FROM 'CSV/inventory.stock_transfers.csv' WITH (FORMAT csv, HEADER true);
\copy "inventory"."stock_transfer_lines" FROM 'CSV/inventory.stock_transfer_lines.csv' WITH (FORMAT csv, HEADER true);
\copy "inventory"."stock_adjustments" FROM 'CSV/inventory.stock_adjustments.csv' WITH (FORMAT csv, HEADER true);
\copy "inventory"."inventory_reservations" FROM 'CSV/inventory.inventory_reservations.csv' WITH (FORMAT csv, HEADER true);
\copy "inventory"."cycle_count_headers" FROM 'CSV/inventory.cycle_count_headers.csv' WITH (FORMAT csv, HEADER true);
\copy "inventory"."cycle_count_lines" FROM 'CSV/inventory.cycle_count_lines.csv' WITH (FORMAT csv, HEADER true);

-- Schema: manufacturing
\copy "manufacturing"."work_centres" FROM 'CSV/manufacturing.work_centres.csv' WITH (FORMAT csv, HEADER true);
\copy "manufacturing"."machines" FROM 'CSV/manufacturing.machines.csv' WITH (FORMAT csv, HEADER true);
\copy "manufacturing"."production_routings" FROM 'CSV/manufacturing.production_routings.csv' WITH (FORMAT csv, HEADER true);
\copy "manufacturing"."routing_operations" FROM 'CSV/manufacturing.routing_operations.csv' WITH (FORMAT csv, HEADER true);
\copy "manufacturing"."production_orders" FROM 'CSV/manufacturing.production_orders.csv' WITH (FORMAT csv, HEADER true);
\copy "manufacturing"."production_order_operations" FROM 'CSV/manufacturing.production_order_operations.csv' WITH (FORMAT csv, HEADER true);
\copy "manufacturing"."material_consumption" FROM 'CSV/manufacturing.material_consumption.csv' WITH (FORMAT csv, HEADER true);
\copy "manufacturing"."production_outputs" FROM 'CSV/manufacturing.production_outputs.csv' WITH (FORMAT csv, HEADER true);
\copy "manufacturing"."downtime_events" FROM 'CSV/manufacturing.downtime_events.csv' WITH (FORMAT csv, HEADER true);
\copy "manufacturing"."quality_inspections" FROM 'CSV/manufacturing.quality_inspections.csv' WITH (FORMAT csv, HEADER true);
\copy "manufacturing"."scrap_rework" FROM 'CSV/manufacturing.scrap_rework.csv' WITH (FORMAT csv, HEADER true);

-- Schema: quality
\copy "quality"."inspection_plans" FROM 'CSV/quality.inspection_plans.csv' WITH (FORMAT csv, HEADER true);
\copy "quality"."inspection_characteristics" FROM 'CSV/quality.inspection_characteristics.csv' WITH (FORMAT csv, HEADER true);
\copy "quality"."inspection_lots" FROM 'CSV/quality.inspection_lots.csv' WITH (FORMAT csv, HEADER true);
\copy "quality"."inspection_results" FROM 'CSV/quality.inspection_results.csv' WITH (FORMAT csv, HEADER true);
\copy "quality"."quality_nonconformances" FROM 'CSV/quality.quality_nonconformances.csv' WITH (FORMAT csv, HEADER true);
\copy "quality"."quality_dispositions" FROM 'CSV/quality.quality_dispositions.csv' WITH (FORMAT csv, HEADER true);
\copy "quality"."corrective_actions" FROM 'CSV/quality.corrective_actions.csv' WITH (FORMAT csv, HEADER true);
\copy "quality"."customer_complaints" FROM 'CSV/quality.customer_complaints.csv' WITH (FORMAT csv, HEADER true);
\copy "quality"."complaint_resolutions" FROM 'CSV/quality.complaint_resolutions.csv' WITH (FORMAT csv, HEADER true);
\copy "quality"."quality_audits" FROM 'CSV/quality.quality_audits.csv' WITH (FORMAT csv, HEADER true);
\copy "quality"."quality_audit_findings" FROM 'CSV/quality.quality_audit_findings.csv' WITH (FORMAT csv, HEADER true);

-- Schema: sales
\copy "sales"."customers" FROM 'CSV/sales.customers.csv' WITH (FORMAT csv, HEADER true);
\copy "sales"."customer_sites" FROM 'CSV/sales.customer_sites.csv' WITH (FORMAT csv, HEADER true);
\copy "sales"."customer_contacts" FROM 'CSV/sales.customer_contacts.csv' WITH (FORMAT csv, HEADER true);
\copy "sales"."dealers" FROM 'CSV/sales.dealers.csv' WITH (FORMAT csv, HEADER true);
\copy "sales"."sales_representatives" FROM 'CSV/sales.sales_representatives.csv' WITH (FORMAT csv, HEADER true);
\copy "sales"."sales_quotations" FROM 'CSV/sales.sales_quotations.csv' WITH (FORMAT csv, HEADER true);
\copy "sales"."sales_quotation_lines" FROM 'CSV/sales.sales_quotation_lines.csv' WITH (FORMAT csv, HEADER true);
\copy "sales"."sales_orders" FROM 'CSV/sales.sales_orders.csv' WITH (FORMAT csv, HEADER true);
\copy "sales"."sales_order_lines" FROM 'CSV/sales.sales_order_lines.csv' WITH (FORMAT csv, HEADER true);
\copy "sales"."shipments" FROM 'CSV/sales.shipments.csv' WITH (FORMAT csv, HEADER true);
\copy "sales"."shipment_lines" FROM 'CSV/sales.shipment_lines.csv' WITH (FORMAT csv, HEADER true);
\copy "sales"."sales_invoices" FROM 'CSV/sales.sales_invoices.csv' WITH (FORMAT csv, HEADER true);
\copy "sales"."sales_invoice_lines" FROM 'CSV/sales.sales_invoice_lines.csv' WITH (FORMAT csv, HEADER true);
\copy "sales"."customer_payments" FROM 'CSV/sales.customer_payments.csv' WITH (FORMAT csv, HEADER true);
\copy "sales"."payment_allocations" FROM 'CSV/sales.payment_allocations.csv' WITH (FORMAT csv, HEADER true);
\copy "sales"."sales_returns" FROM 'CSV/sales.sales_returns.csv' WITH (FORMAT csv, HEADER true);
\copy "sales"."sales_return_lines" FROM 'CSV/sales.sales_return_lines.csv' WITH (FORMAT csv, HEADER true);
\copy "sales"."dealer_targets" FROM 'CSV/sales.dealer_targets.csv' WITH (FORMAT csv, HEADER true);
\copy "sales"."dealer_commissions" FROM 'CSV/sales.dealer_commissions.csv' WITH (FORMAT csv, HEADER true);

-- Schema: finance
\copy "finance"."chart_of_accounts" FROM 'CSV/finance.chart_of_accounts.csv' WITH (FORMAT csv, HEADER true);
\copy "finance"."cost_centres" FROM 'CSV/finance.cost_centres.csv' WITH (FORMAT csv, HEADER true);
\copy "finance"."fiscal_periods" FROM 'CSV/finance.fiscal_periods.csv' WITH (FORMAT csv, HEADER true);
\copy "finance"."journal_entries" FROM 'CSV/finance.journal_entries.csv' WITH (FORMAT csv, HEADER true);
\copy "finance"."journal_lines" FROM 'CSV/finance.journal_lines.csv' WITH (FORMAT csv, HEADER true);
\copy "finance"."budgets" FROM 'CSV/finance.budgets.csv' WITH (FORMAT csv, HEADER true);
\copy "finance"."budget_lines" FROM 'CSV/finance.budget_lines.csv' WITH (FORMAT csv, HEADER true);
\copy "finance"."customer_invoices" FROM 'CSV/finance.customer_invoices.csv' WITH (FORMAT csv, HEADER true);
\copy "finance"."customer_receipts" FROM 'CSV/finance.customer_receipts.csv' WITH (FORMAT csv, HEADER true);
\copy "finance"."receipt_allocations" FROM 'CSV/finance.receipt_allocations.csv' WITH (FORMAT csv, HEADER true);
\copy "finance"."supplier_bills" FROM 'CSV/finance.supplier_bills.csv' WITH (FORMAT csv, HEADER true);
\copy "finance"."supplier_payments" FROM 'CSV/finance.supplier_payments.csv' WITH (FORMAT csv, HEADER true);
\copy "finance"."supplier_payment_allocations" FROM 'CSV/finance.supplier_payment_allocations.csv' WITH (FORMAT csv, HEADER true);
\copy "finance"."expenses" FROM 'CSV/finance.expenses.csv' WITH (FORMAT csv, HEADER true);
\copy "finance"."fixed_assets" FROM 'CSV/finance.fixed_assets.csv' WITH (FORMAT csv, HEADER true);
\copy "finance"."asset_depreciation" FROM 'CSV/finance.asset_depreciation.csv' WITH (FORMAT csv, HEADER true);
\copy "finance"."tax_transactions" FROM 'CSV/finance.tax_transactions.csv' WITH (FORMAT csv, HEADER true);
\copy "finance"."bank_accounts" FROM 'CSV/finance.bank_accounts.csv' WITH (FORMAT csv, HEADER true);
\copy "finance"."bank_transactions" FROM 'CSV/finance.bank_transactions.csv' WITH (FORMAT csv, HEADER true);
\copy "finance"."bank_reconciliations" FROM 'CSV/finance.bank_reconciliations.csv' WITH (FORMAT csv, HEADER true);

COMMIT;

# SQL Business CaseStudy Portfolio Project
## Introduction
Danny spotted a market opportunity and launched **Foodie-Fi**, a streaming platform dedicated to food-related content, like Netflix but focused on cooking shows. Founded in 2020, Foodie-Fi offers monthly and annual subscriptions with unlimited access to exclusive food videos worldwide, using data-driven insights to guide investments and product features.
## Business Problem
Danny is finding it difficult to make the right investment decisions because he doesn’t have enough data-driven insights. Without clear data to guide him, there’s a chance that resources could be used in the wrong areas, leading to investments that don’t bring the best results.
## Goals
Danny’s goal is to use subscription data to guide smarter investment decisions and support the development of new features. With a data-driven approach, he seeks to improve decision-making, allocate resources more efficiently, and fuel business growth by aligning investments with customer needs and market opportunities.
## Stakeholder(s)
C level executives/Founder
## Table1: Plans
-- Customers choose plans (Basic or Pro) when signing up for Foodie-Fi.<br>
-- Basic plan: Limited access, monthly subscription at $9.90.<br> 
-- Pro plan: No watch time limits, offline video downloads. Monthly subscription starts at $19.90 or annual subscription at $199.<br>
-- Customers get a 7-day free trial, automatically continuing with Pro monthly unless they cancel, downgrade to Basic, or upgrade to Annual Pro.<br>
-- When customers cancel, they have a churn plan record with null price but continue until the billing period ends.
## Table2: Subscriptions
-- Customer subscriptions have start dates corresponding to their specific "plan_id".<br>
 -- Downgrades or cancellations of subscriptions result in the higher plan remaining in place until the current period ends.<br>
 -- "start_date" in the subscriptions table reflects the date when the plan change occurs.<br> 
-- Upgrades from a basic plan to a pro or annual pro plan take effect immediately.<br> 
-- Churned customers retain access until the end of their billing period.<br> 
-- The "start_date" technically represents the day they decided to cancel the service.<br>

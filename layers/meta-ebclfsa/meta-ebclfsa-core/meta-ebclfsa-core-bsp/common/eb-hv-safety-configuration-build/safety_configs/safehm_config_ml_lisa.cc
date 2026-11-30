/*
 * Copyright (C) 2025 Elektrobit Automotive GmbH.
 * All rights reserved
 *
 */
#ifndef SAFEHM_CONFIGURATION_H
#define SAFEHM_CONFIGURATION_H


#include <l4/safehm_config/safehm_config_defines.hpp>
#include <l4/safehm_config/safehm_config_types.hpp>
#include <l4/libsalt/salt_apps>

using namespace SafeHM;

constexpr unsigned IPC_CAP                  = SALT::CHILD_FIRST_IPC_CAP_INDEX;
constexpr unsigned report_period_in_ms      = 2999U;
#ifdef TARGET_PLATFORM_VIRT
  constexpr unsigned initial_wait_in_ms = 90000U;  // qemu
#else 
  constexpr unsigned initial_wait_in_ms = 25000U;  // s32g
#endif
constexpr unsigned num_of_tolerance_periods = 0U;
constexpr unsigned log_level                = LogLevel::NONE;

static Client_data_t config_clients[] =
{
  // entry illustration: "{ <l4_addr_t health_indication>, <unsigned id>, <unsigned use_fault_indication> },"
  // health_indication: start of page + offset WDG_REG_COUNTER_LO
  { 0x0c0610000 + 0x8, 21, 1 },
  { 0x0c0620000 + 0x8, 22, 0 },
};

/* Layout in memory based on preceding static content definitions */
safehm_data_store_t safehm_config_data __attribute__((section(".entry_point"))) =
{
/* === DO NOT MODIFY - KEEP PROVIDED DEFINITIONS === */
  /* .magic                       = */ SAFEHM_CONFIG_ID,
  /* .major                       = */ Major,
  /* .minor                       = */ Minor,
  /* .patch                       = */ Patch,
/* === FREE TO BE USE BY PROJECTS - NOT USED BY SAFEHM === */  
  /* .project                     = */ 0U,
/* === DO NOT MODIFY - ADAPT PROVIDED DEFINITIONS === */
  /* .IPC_CAPABLITY_INDEX         = */ IPC_CAP,
  /* .reporting_period            = */ report_period_in_ms,
  /* .initial_wait                = */ initial_wait_in_ms,
  /* .num_of_clients              = */ (sizeof(config_clients) / sizeof(Client_data_t)),
  /* .num_of_tolerance_periods    = */ num_of_tolerance_periods,
  /* .log_level                   = */ log_level,
  /* .pad                         = */ 0x000EB000U,
  /* .clients                     = */ config_clients,
};

#endif

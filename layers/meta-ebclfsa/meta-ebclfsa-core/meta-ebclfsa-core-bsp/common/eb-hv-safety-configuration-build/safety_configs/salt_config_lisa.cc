/*
 * Copyright (C) 2025 Elektrobit Automotive GmbH.
 * All rights reserved
 *
 */
#ifndef SALT_CONFIGURATION_H
#define SALT_CONFIGURATION_H

#include <l4/salt_config_defines/salt_config_defines.hpp>
#include <l4/salt_config_defines/salt_config_types.hpp>
#include <l4/salt_config_defines/plat_config.hpp>

#include <l4/libsalt/salt_apps> // CHILD_FIRST_IPC_INDEX

#include <l4/sys/consts.h>

using namespace SALT;


#ifdef TARGET_PLATFORM_S32G
static constexpr l4_uint32_t qm_core = S32G::Core_phys_id_A53_0; 			// boot core
static unsigned safety_cores[] = { S32G::Core_phys_id_A53_3 };
static const l4_umword_t shm_phys_ml = 0x840A6000;
static const l4_umword_t shm_phys_lisa = 0x840A5000;
static const l4_umword_t qm_logbuffer_addr = 0xc0500000;		// dummy - currently klog is granted to QM root
static const l4_umword_t ram_base = 0x84000000;             // used to find a backing memory for safehm instances

#elif defined(TARGET_PLATFORM_VIRT)
static constexpr l4_uint32_t qm_core = VIRT::Core_phys_id_AXX_0; 			// boot core
static unsigned safety_cores[] = { VIRT::Core_phys_id_AXX_3 };
static const l4_umword_t shm_phys_ml = 0x40174000;
static const l4_umword_t shm_phys_lisa = 0x40173000;
static const l4_umword_t qm_logbuffer_addr = 0x7b100000; 		// dummy - currently klog is granted to QM root
static const l4_umword_t ram_base = 0x40000000;             // used to find a backing memory for safehm instances

#elif defined(TARGET_PLATFORM_RCAR4)
static constexpr l4_uint32_t qm_core = RCAR4::Core_phys_id_A55_0; 			// boot core
static unsigned safety_cores[] = { RCAR4::Core_phys_id_A55_3 };
static const l4_umword_t shm_phys_ml = 0x480101000ULL;
static const l4_umword_t shm_phys_lisa = 0x480100000ULL;
static const l4_umword_t qm_logbuffer_addr = 0x480000000ULL; 		// dummy - currently klog is granted to QM root
static const l4_umword_t ram_base = 0x48000000;             // used to find a backing memory for safehm instances

#elif defined(TARGET_PLATFORM_ME_SV62)
static constexpr l4_uint32_t qm_core = ME_SV62::Core_phys_id_A53_0; 			// boot core
static unsigned safety_cores[] = { ME_SV62::Core_phys_id_A53_3 };
static const l4_umword_t shm_phys_ml = 0x8800A6000;
static const l4_umword_t shm_phys_lisa = 0x8800A5000;
static const l4_umword_t qm_logbuffer_addr = 0xf0300000;		// dummy - currently klog is granted to QM root
static const l4_umword_t ram_base = 0x880000000;             // used to find a backing memory for safehm instances

#elif TARGET_PLATFORM_VEK280
static constexpr l4_uint32_t qm_core = VEK280::Core_phys_id_A72_0;
static unsigned safety_cores[] = { VEK280::Core_phys_id_A72_1 };
static const l4_umword_t shm_phys_ml = 0x20A6000;
static const l4_umword_t shm_phys_lisa = 0x20A5000;
static const l4_umword_t qm_logbuffer_addr = 0x7e100000;
static const l4_umword_t ram_base = 0x2000000;

#else
#error Platform not supported by salt
#endif

constexpr l4_addr_t const utcb_area_start = 0xb3000000UL; 				// use previous define/value
constexpr l4_addr_t const fb_utcb_start = ~0UL; 					// use fallback (utcb by kernel)

/* config safety apps */
static create_safety_app_params_t config_create_safety_calls[] =
{
  /* app_id 0 */ { "health_signal_handler", safety_cores, utcb_area_start, 0, 0, 0, 1, 0xff },
  /* app_id 1 */ {"safe_health_monitor", safety_cores, utcb_area_start, ram_base + 0x700000, 24, 0, 1, 0xff }, // ex-safeHM_lisa
  /* app_id 2 */ {"safe_health_monitor", safety_cores, utcb_area_start, ram_base + 0x730000, 24, 0, 1, 0xff }, // ex-safeHM_ml
  /* app_id 3 */ {"safe_health_monitor", safety_cores, utcb_area_start, ram_base + 0x760000, 24, 0, 1, 0xff }, // ex-safeHM_ml_lisa
};

/* config QM root task and QM log buffer */
static create_qm_root_params_t config_create_qm_root_call[] = { 
  { "moe", qm_logbuffer_addr, fb_utcb_start, 0, 0, 0, qm_core, 0, 1, 0 }
};

/* config add ipc */

static Participant_data_t config_sa_clients_lisa[] = {
  { CHILD_FIRST_IPC_CAP_INDEX, 1 },
};

static Participant_data_t config_sa_clients_ml[] = {
  { CHILD_FIRST_IPC_CAP_INDEX, 2 },
};

static Participant_data_t config_sa_clients_both[] = {
  { CHILD_FIRST_IPC_CAP_INDEX, 3 },
};

static add_ipc_paramts_t config_add_ipc_calls[] =
{
  // create ipc-gate to connect safehm's with health signal handler (HSH)

  // first is safehm for ml and lisa > hsh configured for that gate relates to toggle pin 21
  { config_sa_clients_both, { CHILD_FIRST_IPC_CAP_INDEX, 0 }, 1 },

  // second is safehm for only ml > hsh configured for that gate relates to toggle pin 22
  { config_sa_clients_ml, { CHILD_FIRST_IPC_CAP_INDEX + L4_CAP_OFFSET, 0 }, 1 },

  // third is safehm for only lisa > hsh configured for that gate relates to toggle pin 6
  { config_sa_clients_lisa, { CHILD_FIRST_IPC_CAP_INDEX + L4_CAP_OFFSET * 2, 0 }, 1 },
};

/* config map iomem */
static map_iomem_param_t config_map_iomem_calls[] =
{
#ifdef TARGET_PLATFORM_S32G
  // map SIUL2 related iomem (GPIO pins 0 - 101) on s32g2 and g3
  { 0x4009C000, 0x4009C000, 0, 2, 0, 0, 0, 0 },
#endif
};

/* config map mem */
static map_mem_param_t config_map_mem_calls[] =
{
  /* phys_address, virt_address, app_id, num_pages, safety_only, app_only, zero_mem, cache_opt, access_rights */
  /// map shared memory - on QM side the pages will be available as dataspaces in lua script via L4.Env
  /// (e.g. L4.Env.eb_aux_mem_0 contains the first map_mem to QM root - the number at the end is a index value)
  { shm_phys_ml, 0x0c0610000, 3, 1, 0, 0, 1, L4_FPAGE_CACHEABLE, L4_FPAGE_RW },
  { shm_phys_lisa, 0x0c0620000, 3, 1, 0, 0, 1, L4_FPAGE_CACHEABLE, L4_FPAGE_RW },
  { shm_phys_ml, 0x0c0610000, 2, 1, 0, 0, 0, L4_FPAGE_CACHEABLE, L4_FPAGE_RW },
  { shm_phys_lisa, 0x0c0620000, 1, 1, 0, 0, 0, L4_FPAGE_CACHEABLE, L4_FPAGE_RW },
  
  /// map 1to1 to qm root also - I guess this will not change something since moe doesn't collect it by itstelf (rm)
  { shm_phys_ml, shm_phys_ml, QM_ROOT_APP_ID, 1, 0, 0, 0, L4_FPAGE_CACHEABLE, L4_FPAGE_RWX },
  { shm_phys_lisa, shm_phys_lisa, QM_ROOT_APP_ID, 1, 0, 0, 0, L4_FPAGE_CACHEABLE, L4_FPAGE_RWX },
};

/* config map kip */
static map_kip_param_t config_map_kip_calls[] =
{
};

/* config safety exclusive irqs */
static unsigned safety_exclusive_irqs[] = {};

/* config map module pages */
static map_module_pages_t config_map_module_pages[] =
{
  /* { module_name, virt_addr_start, phys_addr_start, virt_num_pages, phys_num_pages, app_id, cache_opt access rights } */
  { "safehm_config_lisa",     0x10000000, 0, 1UL, 0UL, 1, L4_FPAGE_CACHEABLE, L4_FPAGE_RO },
  { "safehm_config_ml",       0x10000000, 0, 1UL, 0UL, 2, L4_FPAGE_CACHEABLE, L4_FPAGE_RO },
  { "safehm_config_ml_lisa",  0x10000000, 0, 1UL, 0UL, 3, L4_FPAGE_CACHEABLE, L4_FPAGE_RO },
};

static protect_iomem_area_t config_protect_iomem_area[] =
{
};

static constexpr unsigned const log_config_mode = 2U;

/* Layout in memory based on preceding static content definitions */
salt_data_store_t salt_config_data __attribute__((section(".entry_point"))) =
{
/* === DO NOT MODIFY - KEEP PROVIDED DEFINITIONS === */
  /* .magic                       = */ SALT_CONFIG_ID,
  /* .major                       = */ Major,
  /* .minor                       = */ Minor,
  /* .patch                       = */ Patch,
/* === FREE TO BE USE BY PROJECTS - NOT USED BY SALT === */
  /* .project                     = */ 0U,
/* === DO NOT MODIFY - ADAPT PROVIDED DEFINITIONS === */
  /* .num_create_safety_app       = */ (sizeof(config_create_safety_calls) / sizeof(create_safety_app_params_t)),
  /* .num_qm_root                 = */ (sizeof(config_create_qm_root_call) / sizeof(create_qm_root_params_t)),
  /* .num_add_ipc                 = */ (sizeof(config_add_ipc_calls)       / sizeof(add_ipc_paramts_t)),
  /* .num_map_iomem               = */ (sizeof(config_map_iomem_calls)     / sizeof(map_iomem_param_t)),
  /* .num_map_mem                 = */ (sizeof(config_map_mem_calls)       / sizeof(map_mem_param_t)),
  /* .num_map_kip                 = */ (sizeof(config_map_kip_calls)       / sizeof(map_kip_param_t)),
  /* .num_set_safety_excl_irqs    = */ (sizeof(safety_exclusive_irqs)      / sizeof(unsigned)),
  /* .num_map_module_pages        = */ (sizeof(config_map_module_pages)    / sizeof(map_module_pages_t)),
  /* .num_protect_iomem_area      = */ (sizeof(config_protect_iomem_area)  / sizeof(protect_iomem_area_t)),
  /* .log_config_mode             = */ log_config_mode,
  /* .create_safety_app_param     = */ config_create_safety_calls,
  /* .create_qm_root_param        = */ config_create_qm_root_call,
  /* .add_ipc_param               = */ config_add_ipc_calls,
  /* .map_iomem_param             = */ config_map_iomem_calls,
  /* .map_mem_param               = */ config_map_mem_calls,
  /* .map_kip_param               = */ config_map_kip_calls,
  /* .safety_exclusive_irqs       = */ safety_exclusive_irqs,
  /* .map_module_pages            = */ config_map_module_pages,
  /* .protect_iomem_area          = */ config_protect_iomem_area,
};

#endif


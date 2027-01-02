// Just the header and whether we can select or not
export type PowerMonitorMainData = {
  powermonitor: string;
  select_monitor: number;
};

// The base console data
export type ConsoleSelectedViewData = {
  powermonitor: string;
  history: GridHistory;
  display_data: DisplayDataWrapper;
  select_monitor: number;
  no_powernet: number;
};

// Holder for the history chart
export type GridHistory = {
  supply: number[];
  demand: number[];
};

// Holder for the further objects
export type DisplayDataWrapper = {
  load: LoadData;
  supply: SupplyData;
};

// Load holder
export type LoadData = {
  apcs: APC[];
  storage: SMES[];
  other: GenericPowerDevice[];
};

// Supply holder
export type SupplyData = {
  gens: GenericPowerDevice[];
  storage: SMES[];
  other: GenericPowerDevice[];
};

// The base type for all monitorable objects
export type BasePowerType = {
  name: string;
  x: number;
  y: number;
  uid: string;
};

// APCs
export type APC = BasePowerType & {
  equipment: string;
  equipmentLoad: number;
  lighting: string;
  lightingLoad: number;
  environment: string;
  environmentLoad: number;
  totalLoad: number;
  cellPct: number;
  cellStatus: string;
};

// Storage units (SMES & Transformer)
export type SMES = BasePowerType & {
  inputEnabled: number;
  inputLevel: number;
  outputEnabled: number;
  outputLevel: number;
  chargeLevel: number;
};

// Generic deviceS (just a status string)
export type GenericPowerDevice = BasePowerType & {
  status: string;
};

import { BooleanLike } from 'tgui-core/react';

export type MainData = {
  isoperator: BooleanLike;
  name: string;
  integrity: number;
  integrity_max: number;
  power_level: number;
  power_max: number;
  mecha_flags: number;
  mechflag_keys: string[];
  internals_pressure: number | null;
  cabin_pressure: number;
  cabin_pressure_target: number;
  cabin_pressure_warning: number;
  cabin_pressure_hazard: number;
  dna_lock: string | null;
};

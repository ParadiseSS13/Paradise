import { useState } from 'react';
import { Box, Button } from 'tgui-core/components';

import { useBackend } from '../../backend';
import { NanoMap } from '../../components';
import { ConsoleSelectedViewData } from './DataStructures';

type MarkerHolder = {
  x: number;
  y: number;
  uid: string;
  tooltip: string;
  color: string;
  icon: string;
  key: string;
};

export const MapView = () => {
  const { data } = useBackend<ConsoleSelectedViewData>();
  const { display_data } = data;
  const { supply, load } = display_data;

  const [selectedCategory, setSelectedCategory] = useState('load');

  const [loadShowApcs, setLoadShowApcs] = useState(0);
  const [loadShowStorage, setLoadShowStorage] = useState(0);
  const [loadShowOther, setLoadShowOther] = useState(0);

  const [supplyShowGens, setSupplyShowGens] = useState(0);
  const [supplyShowStorage, setSupplyShowStorage] = useState(0);
  const [supplyShowOther, setSupplyShowOther] = useState(0);

  let markers: MarkerHolder[] = [];

  const batteryIcon = (charge: number) => {
    if (charge === 100) {
      return 'battery-full';
    }
    if (charge > 75) {
      return 'battery-three-quarters';
    }
    if (charge > 50) {
      return 'battery-half';
    }
    if (charge > 25) {
      return 'battery-quarter';
    }

    return 'battery-empty';
  };

  const batteryColour = (charge: number) => {
    if (charge === 100 || charge > 75) {
      return 'green';
    }
    if (charge > 25) {
      return 'orange';
    }

    return 'red';
  };

  if (selectedCategory === 'load') {
    if (loadShowApcs) {
      load.apcs.forEach((a) => {
        const thismarker: MarkerHolder = {
          x: a.x,
          y: a.y,
          tooltip: `${a.name} (${a.cellPct}%)`,
          key: a.uid,
          color: batteryColour(a.cellPct),
          icon: batteryIcon(a.cellPct),
          uid: a.uid,
        };
        markers.push(thismarker);
      });
    }

    if (loadShowStorage) {
      load.storage.forEach((a) => {
        const thismarker: MarkerHolder = {
          x: a.x,
          y: a.y,
          tooltip: `${a.name} (${a.chargeLevel}%)`,
          key: a.uid,
          color: batteryColour(a.chargeLevel),
          icon: batteryIcon(a.chargeLevel),
          uid: a.uid,
        };
        markers.push(thismarker);
      });
    }

    if (loadShowOther) {
      load.other.forEach((a) => {
        const thismarker: MarkerHolder = {
          x: a.x,
          y: a.y,
          tooltip: `${a.name} - ${a.status}`,
          key: a.uid,
          color: 'blue',
          icon: 'circle',
          uid: a.uid,
        };
        markers.push(thismarker);
      });
    }
  }

  if (selectedCategory === 'supply') {
    if (supplyShowGens) {
      supply.gens.forEach((a) => {
        const thismarker: MarkerHolder = {
          x: a.x,
          y: a.y,
          tooltip: `${a.name} - ${a.status}`,
          key: a.uid,
          color: 'blue',
          icon: 'circle',
          uid: a.uid,
        };
        markers.push(thismarker);
      });
    }

    if (supplyShowStorage) {
      supply.storage.forEach((a) => {
        const thismarker: MarkerHolder = {
          x: a.x,
          y: a.y,
          tooltip: `${a.name} (${a.chargeLevel}%)`,
          key: a.uid,
          color: batteryColour(a.chargeLevel),
          icon: batteryIcon(a.chargeLevel),
          uid: a.uid,
        };
        markers.push(thismarker);
      });
    }

    if (supplyShowOther) {
      supply.other.forEach((a) => {
        const thismarker: MarkerHolder = {
          x: a.x,
          y: a.y,
          tooltip: `${a.name} - ${a.status}`,
          key: a.uid,
          color: 'blue',
          icon: 'circle',
          uid: a.uid,
        };
        markers.push(thismarker);
      });
    }
  }

  const consumersCheckboxes = (
    <Box align="right">
      <Box inline mr={2} color="label">
        Show:
      </Box>
      <Button.Checkbox checked={loadShowApcs === 1} onClick={() => setLoadShowApcs(loadShowApcs === 1 ? 0 : 1)}>
        APCs
      </Button.Checkbox>
      <Button.Checkbox
        checked={loadShowStorage === 1}
        onClick={() => setLoadShowStorage(loadShowStorage === 1 ? 0 : 1)}
      >
        Storage
      </Button.Checkbox>
      <Button.Checkbox checked={loadShowOther === 1} onClick={() => setLoadShowOther(loadShowOther === 1 ? 0 : 1)}>
        Other
      </Button.Checkbox>
    </Box>
  );

  const supplyCheckboxes = (
    <Box align="right">
      <Box inline mr={2} color="label">
        Show:
      </Box>
      <Button.Checkbox checked={supplyShowGens === 1} onClick={() => setSupplyShowGens(supplyShowGens === 1 ? 0 : 1)}>
        Generators
      </Button.Checkbox>
      <Button.Checkbox
        checked={supplyShowStorage === 1}
        onClick={() => setSupplyShowStorage(supplyShowStorage === 1 ? 0 : 1)}
      >
        Storage
      </Button.Checkbox>
      <Button.Checkbox
        checked={supplyShowOther === 1}
        onClick={() => setSupplyShowOther(supplyShowOther === 1 ? 0 : 1)}
      >
        Other
      </Button.Checkbox>
    </Box>
  );

  return (
    <>
      <Box align="right">
        <Box inline mr={2} color="label">
          Category:
        </Box>
        <Button.Checkbox checked={selectedCategory === 'load'} onClick={() => setSelectedCategory('load')}>
          Power Consumers
        </Button.Checkbox>
        <Button.Checkbox checked={selectedCategory === 'supply'} onClick={() => setSelectedCategory('supply')}>
          Power Suppliers
        </Button.Checkbox>
      </Box>
      {selectedCategory === 'load' ? consumersCheckboxes : supplyCheckboxes}

      <Box height="526px" mb="0.5rem" overflow="hidden">
        <NanoMap>
          {markers.map((at) => (
            <NanoMap.MarkerIcon key={at.uid} x={at.x} y={at.y} tooltip={at.tooltip} color={at.color} icon={at.icon} />
          ))}
        </NanoMap>
      </Box>
    </>
  );
};

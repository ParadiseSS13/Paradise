import { sortBy } from 'lodash';
import { useState } from 'react';
import { Box, Button, ColorBox, Icon, Table, Tooltip } from 'tgui-core/components';
import { toFixed } from 'tgui-core/math';
import { decodeHtmlEntities } from 'tgui-core/string';

import { useBackend } from '../../backend';
import { APC, ConsoleSelectedViewData } from './DataStructures';

export const ApcView = () => {
  const { data } = useBackend<ConsoleSelectedViewData>();
  const { display_data } = data;
  const [sortByField, setSortByField] = useState('name');

  // Process area data
  let parsedApcs: APC[] = [];

  switch (sortByField) {
    case 'name':
      parsedApcs = sortBy(display_data.load.apcs, (apc) => apc.name);
      break;
    case 'charge':
      parsedApcs = sortBy(display_data.load.apcs, (apc) => -apc.cellPct);
      break;
    case 'draw':
      parsedApcs = sortBy(display_data.load.apcs, (apc) => -apc.totalLoad);
      break;
  }

  return (
    <>
      <Box mb={1}>
        <Box inline mr={2} color="label">
          Sort by:
        </Box>
        <Button.Checkbox checked={sortByField === 'name'} content="Name" onClick={() => setSortByField('name')} />
        <Button.Checkbox checked={sortByField === 'charge'} content="Charge" onClick={() => setSortByField('charge')} />
        <Button.Checkbox checked={sortByField === 'draw'} content="Draw" onClick={() => setSortByField('draw')} />
      </Box>
      <Table>
        <Table.Row header>
          <Table.Cell>Area</Table.Cell>
          <Table.Cell collapsing>Charge</Table.Cell>
          <Table.Cell textAlign="right">Draw</Table.Cell>
          <Table.Cell collapsing>
            <Tooltip content="Equipment">Eqp</Tooltip>
          </Table.Cell>
          <Table.Cell collapsing>
            <Tooltip content="Lighting">Lgt</Tooltip>
          </Table.Cell>
          <Table.Cell collapsing>
            <Tooltip content="Environment">Env</Tooltip>
          </Table.Cell>
        </Table.Row>
        {parsedApcs.map((a) => (
          <Table.Row key={a.uid} className="Table__row candystripe">
            <Table.Cell>{decodeHtmlEntities(a.name)}</Table.Cell>
            <Table.Cell className="Table__cell text-right text-nowrap">
              <ApcCharge charge={a.cellPct} charging={a.cellStatus} />
            </Table.Cell>
            <Table.Cell className="Table__cell text-right text-nowrap">{a.totalLoad}W</Table.Cell>
            <Table.Cell className="Table__cell text-center text-nowrap">
              <ApcStatusColourBox status={a.equipment} draw={a.equipmentLoad} />
            </Table.Cell>
            <Table.Cell className="Table__cell text-center text-nowrap">
              <ApcStatusColourBox status={a.lighting} draw={a.lightingLoad} />
            </Table.Cell>
            <Table.Cell className="Table__cell text-center text-nowrap">
              <ApcStatusColourBox status={a.environment} draw={a.environmentLoad} />
            </Table.Cell>
          </Table.Row>
        ))}
      </Table>
    </>
  );
};

const ApcCharge = (props: { charging: string; charge: number }) => {
  const { charging, charge } = props;
  let icon_name = '';
  switch (charging) {
    case 'N':
      if (charge > 50) icon_name = 'battery-half';
      else icon_name = 'battery-quarter';
      break;
    case 'C':
      icon_name = 'bolt';
      break;
    case 'F':
      icon_name = 'battery-full';
      break;
    case 'M':
      icon_name = 'slash';
      break;
  }
  return (
    <>
      <Icon
        width="18px"
        textAlign="center"
        name={icon_name}
        color={
          (charging === 'N' && (charge > 50 ? 'yellow' : 'red')) ||
          (charging === 'C' && 'yellow') ||
          (charging === 'F' && 'green') ||
          (charging === 'M' && 'orange') ||
          'white'
        }
      />
      <Box inline width="36px" textAlign="right">
        {toFixed(charge) + '%'}
      </Box>
    </>
  );
};

const ApcStatusColourBox = (props: { status: string; draw: number }) => {
  let auto;
  let active;
  const { status, draw } = props;
  switch (status) {
    case 'AOn':
      auto = true;
      active = true;
      break;
    case 'AOff':
      auto = true;
      active = false;
      break;
    case 'On':
      auto = false;
      active = true;
      break;
    case 'Off':
      auto = false;
      active = false;
      break;
  }
  const tooltipText = (active ? 'On' : 'Off') + ` [${auto ? 'auto' : 'manual'}] | ${draw}W`;
  return (
    <Tooltip content={tooltipText}>
      <ColorBox color={active ? 'good' : 'bad'} content={auto ? undefined : 'M'} />
    </Tooltip>
  );
};

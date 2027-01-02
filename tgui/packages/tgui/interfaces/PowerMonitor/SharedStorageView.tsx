import { Box, Icon, Table } from 'tgui-core/components';
import { toFixed } from 'tgui-core/math';
import { decodeHtmlEntities } from 'tgui-core/string';

import { SMES } from './DataStructures';

export const SharedStorageView = (props: { smes: SMES[] }) => {
  const { smes } = props;

  const SmesIcon = (props: { enabled: number; level: number }) => {
    const { enabled, level } = props;

    return (
      <>
        <Icon name="power-off" color={enabled ? 'green' : 'red'} />
        {toFixed(level / 1000)} kW
      </>
    );
  };

  return (
    <Table>
      <Table.Row header>
        <Table.Cell>Area</Table.Cell>
        <Table.Cell collapsing>Charge</Table.Cell>
        <Table.Cell textAlign="right">Input</Table.Cell>
        <Table.Cell textAlign="right">Output</Table.Cell>
      </Table.Row>
      {smes.map((s) => (
        <Table.Row key={s.uid} className="Table__row candystripe">
          <Table.Cell>{decodeHtmlEntities(s.name)}</Table.Cell>
          <Table.Cell className="Table__cell text-right text-nowrap">
            <SmesCharge charge={s.chargeLevel} />
          </Table.Cell>
          <Table.Cell className="Table__cell text-right text-nowrap">
            <SmesIcon level={s.inputLevel} enabled={s.inputEnabled} />
          </Table.Cell>
          <Table.Cell className="Table__cell text-right text-nowrap">
            <SmesIcon level={s.outputLevel} enabled={s.outputEnabled} />
          </Table.Cell>
        </Table.Row>
      ))}
    </Table>
  );
};

const SmesCharge = (props: { charge: number }) => {
  const { charge } = props;
  let icon_name = 'battery-empty';
  let icon_colour = 'red';

  if (charge === 100) {
    icon_name = 'battery-full';
    icon_colour = 'green';
  } else if (charge > 75) {
    icon_name = 'battery-three-quarters';
    icon_colour = 'green';
  } else if (charge > 50) {
    icon_name = 'battery-half';
    icon_colour = 'orange';
  } else if (charge > 25) {
    icon_name = 'battery-quarter';
    icon_colour = 'red';
  }

  return (
    <>
      <Icon width="18px" textAlign="center" name={icon_name} color={icon_colour} />
      <Box inline width="36px" textAlign="right">
        {toFixed(charge) + '%'}
      </Box>
    </>
  );
};

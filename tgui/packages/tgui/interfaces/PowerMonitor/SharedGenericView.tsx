import { Table } from 'tgui-core/components';
import { decodeHtmlEntities } from 'tgui-core/string';

import { GenericPowerDevice } from './DataStructures';

export const SharedGenericView = (props: { devices: GenericPowerDevice[] }) => {
  const { devices } = props;

  return (
    <Table>
      <Table.Row header>
        <Table.Cell>Device</Table.Cell>
        <Table.Cell collapsing>Status</Table.Cell>
      </Table.Row>
      {devices.map((d) => (
        <Table.Row key={d.uid} className="Table__row candystripe">
          <Table.Cell>{decodeHtmlEntities(d.name)}</Table.Cell>
          <Table.Cell className="Table__cell text-right text-nowrap">{d.status}</Table.Cell>
        </Table.Row>
      ))}
    </Table>
  );
};

import { Box, Button, LabeledList, Section, Table } from 'tgui-core/components';

import { useBackend } from '../backend';
import { Window } from '../layouts';

export const RndServer = (props) => {
  const { act, data } = useBackend();
  const { active, network_name, mode, loaded_disk } = data;

  return (
    <Window width={600} height={550} resizable theme="changeling">
      <Window.Content scrollable>
        <Section title="Server Configuration">
          <LabeledList>
            <LabeledList.Item label="Server state">
              <Button
                content={active ? 'On' : 'Off'}
                selected={active}
                icon="power-off"
                onClick={() => act('switch_on')}
              />
            </LabeledList.Item>
            <LabeledList.Item label="Mode">
              <Button
                content={mode ? 'Auto' : 'Store'}
                selected={mode}
                onClick={() => act('mode')}
              />
            </LabeledList.Item>
            <LabeledList.Item label="Link status">
              {network_name === null ? <Box color="red">Unlinked</Box> : <Box color="green">Linked</Box>}
            </LabeledList.Item>
          </LabeledList>
        </Section>
        {network_name === null ? <UnlinkedView /> : <LinkedView />}
        <ServerInfo />
        <DiskInfo />
      </Window.Content>
    </Window>
  );
};

const ServerInfo = (_properties) => {
  const { act, data } = useBackend();
  const { point_gen, total_points, stored_points } = data;
  return(
    <Section title="Server Information">
      <LabeledList>
        {(point_gen.length &&
          point_gen.map((point, i) => (
            <LabeledList.Item label={point.type + " Point Generation"} key={i}>
              {point.amount + " Points per second"}
            </LabeledList.Item>
        ))) || "ERROR"}
        <LabeledList.Divider />
        {(total_points.length &&
          total_points.map((point, i) => (
            <LabeledList.Item label={"Total " + point.type + " Points"} key={i}>
              {point.amount + " Points"}
            </LabeledList.Item>
        ))) || "ERROR"}
        <LabeledList.Divider />
        {(stored_points.length &&
          stored_points.map((point, i) => (
            <LabeledList.Item label={"Stored " + point.type + " Points"} key={i}>
              {point.amount + " Points"}
            </LabeledList.Item>
        ))) || "ERROR"}
      </LabeledList>
    </Section>
  );
};

const DiskInfo = (_properties) => {
  const { act, data } = useBackend();
  const { disk, disk_stored, stored_points } = data;
  return (
    <Section title="Disk Information">
      <LabeledList>
        {(stored_points.length &&
          stored_points.map((point, i) => (
            <LabeledList.Item
              label={"Stored " + point.type + " Points (Server)"}
              key={i}
              buttons={
                disk ?
                <Button
                  icon="file-arrow-down"
                  content="Transfer"
                  onClick={() => act('load', { type: point.type })}
                  tooltip="Send points to inserted disk"
                />
                : ''
              }
            >
              {point.amount + " Points"}
            </LabeledList.Item>
        ))) || "ERROR"}
        <LabeledList.Divider />
        {(disk_stored.length &&
          disk_stored.map((point, i) => (
            <LabeledList.Item label={"Stored " + point.type + " Points (Disk)"} key={i}>
              {point.amount + " Points"}
            </LabeledList.Item>
        ))) ||
            <LabeledList.Item label="Stored Points (Disk)">
              {disk ? "Disk empty" : "No disk inserted"}
            </LabeledList.Item>
        }
        {disk ?
          <LabeledList.Item label="Disk">
            <Button
              content={'Eject'}
              color="red"
              onClick={() => act('eject_disk')}
              icon="arrow-up-from-bracket"
            />
          </LabeledList.Item>
          : ''
        }
      </LabeledList>
    </Section>
  );
};

const LinkedView = (_properties) => {
  const { act, data } = useBackend();
  const { network_name } = data;
  return (
    <Section title="Network Information">
      <LabeledList>
        <LabeledList.Item label="Connected network ID">{network_name}</LabeledList.Item>
        <LabeledList.Item label="Unlink">
          <Button content="Unlink" icon="unlink" color="red" onClick={() => act('unlink')} />
        </LabeledList.Item>
      </LabeledList>
    </Section>
  );
};

const UnlinkedView = (_properties) => {
  const { act, data } = useBackend();
  const { controllers } = data;
  return (
    <Section title="Detected Cores">
      <Table m="0.5rem">
        <Table.Row header>
          <Table.Cell>Network ID</Table.Cell>
          <Table.Cell>Link</Table.Cell>
        </Table.Row>
        {controllers.map((c) => (
          <Table.Row key={c.addr}>
            <Table.Cell>{c.netname}</Table.Cell>
            <Table.Cell>
              <Button
                content="Link"
                icon="link"
                onClick={() =>
                  act('link', {
                    addr: c.addr,
                  })
                }
              />
            </Table.Cell>
          </Table.Row>
        ))}
      </Table>
    </Section>
  );
};

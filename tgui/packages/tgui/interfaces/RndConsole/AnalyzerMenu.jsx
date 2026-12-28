import { Button, LabeledList, Section, Table } from 'tgui-core/components';
import { classes } from 'tgui-core/react';

import { useBackend } from '../../backend';

export const AnalyzerMenu = (props) => {
  const { data, act } = useBackend();

  const { loaded_item, linked_analyzer, can_discover } = data;

  if (!linked_analyzer) {
    return <Section title="Analysis Menu">NO SCIENTIFIC ANALYZER LINKED TO CONSOLE</Section>;
  }

  if (!loaded_item) {
    return <Section title="Analysis Menu">No item loaded. Standing by...</Section>;
  }

  return (
    <>
      <Section
        title="Object Analysis"
        buttons={
          <>
            <Button
              content="Deconstruct"
              icon="microscope"
              onClick={() => {
                act('deconstruct');
              }}
            />
            <Button
              content="Eject"
              icon="eject"
              onClick={() => {
                act('eject_item');
              }}
            />
            {!can_discover || (
              <Button
                content="Discover"
                icon="atom"
                onClick={() => {
                  act('discover');
                }}
              />
            )}
          </>
        }
      >
        <LabeledList>
          <LabeledList.Item label="Name">{loaded_item.name}</LabeledList.Item>
        </LabeledList>
      </Section>
      {loaded_item.analysis_point_type && (
        <Section title="Research Points">
          <Table id="research-points">
            <Table.Row>
              <Table.Cell />
              <Table.Cell header>Point Type</Table.Cell>
              <Table.Cell header>Current</Table.Cell>
              <Table.Cell header>Gained</Table.Cell>
              <Table.Cell header>New Total</Table.Cell>
            </Table.Row>
            <Table.Row>
              <Table.Cell />
              <Table.Cell>{loaded_item.analysis_point_type}</Table.Cell>
              <Table.Cell>{loaded_item.analysis_points_current}</Table.Cell>
              <Table.Cell>{loaded_item.analysis_points_gained}</Table.Cell>
              <Table.Cell className={classes([loaded_item.analysis_points_gained > 0 && 'upgraded-level'])}>{loaded_item.analysis_points_new}</Table.Cell>
            </Table.Row>
          </Table>
        </Section>
      )}
    </>
  );
};

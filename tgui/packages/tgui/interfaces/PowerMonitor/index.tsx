import { useState } from 'react';
import { Box, Button, Icon, Section, Tabs } from 'tgui-core/components';

import { useBackend } from '../../backend';
import { Window } from '../../layouts';
import { ConsoleSelectedViewData, PowerMonitorMainData } from './DataStructures';
import { MainDataView } from './MainDataView';
import { MapView } from './MapView';
import { SelectConsoleView } from './SelectConsoleView';

export const PowerMonitor = () => {
  return (
    <Window width={800} height={700}>
      <Window.Content scrollable>
        <PowerMonitorMainContent />
      </Window.Content>
    </Window>
  );
};

// This constant is so it can be thrown
// into PDAs with minimal effort
export const PowerMonitorMainContent = () => {
  const { data } = useBackend<PowerMonitorMainData>();
  const { powermonitor, select_monitor } = data;
  return (
    <Box m={0}>
      {!powermonitor && select_monitor && <SelectConsoleView />}
      {powermonitor && <ConsoleSelectedView />}
    </Box>
  );
};

const ConsoleSelectedView = () => {
  const { act, data } = useBackend<ConsoleSelectedViewData>();
  const { powermonitor, no_powernet, select_monitor } = data;

  let body;
  if (no_powernet) {
    body = (
      <Box color="bad" textAlign="center">
        <Icon name="exclamation-triangle" size={2} my="0.5rem" />
        <br />
        Warning: The monitor is not connected to power grid via cable!
      </Box>
    );
  } else {
    const [primaryTabIndex, setPrimaryTabIndex] = useState(0);
    const decideTab = (index: number) => {
      switch (index) {
        case 0:
          return <MainDataView />;
        case 1:
          return <MapView />;
        default:
          return "WE SHOULDN'T BE HERE!";
      }
    };

    body = (
      <>
        <Tabs>
          <Tabs.Tab key="DataView" selected={primaryTabIndex === 0} onClick={() => setPrimaryTabIndex(0)}>
            <Icon name="table" /> Data View
          </Tabs.Tab>
          <Tabs.Tab key="MapView" selected={primaryTabIndex === 1} onClick={() => setPrimaryTabIndex(1)}>
            <Icon name="map-marked-alt" /> Map View
          </Tabs.Tab>
        </Tabs>
        {decideTab(primaryTabIndex)}
      </>
    );
  }

  return (
    <Section
      title={powermonitor}
      buttons={
        <Box m={0}>{select_monitor && <Button content="Back" icon="arrow-up" onClick={() => act('return')} />}</Box>
      }
    >
      {body}
    </Section>
  );
};

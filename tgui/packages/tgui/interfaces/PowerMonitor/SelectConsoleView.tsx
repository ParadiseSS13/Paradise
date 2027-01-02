import { Box, Button, Section } from 'tgui-core/components';

import { useBackend } from '../../backend';

type SelectablePowerMonitor = {
  Area: string;
  uid: string;
};

type SelectionViewData = {
  powermonitors: SelectablePowerMonitor[];
};

export const SelectConsoleView = () => {
  const { act, data } = useBackend<SelectionViewData>();
  const { powermonitors } = data;

  return (
    <Section title="Select Power Monitor">
      {powermonitors.map((p) => (
        <Box key={p.uid}>
          <Button icon="arrow-right" onClick={() => act('selectmonitor', { selectmonitor: p.uid })}>
            {p.Area}
          </Button>
        </Box>
      ))}
    </Section>
  );
};

import { Box, Button, LabeledList, Section } from 'tgui-core/components';

import { useBackend } from '../../backend';

export const pda_secbot = (props) => {
  const { act, data } = useBackend();
  const { beepsky } = data;
  const { active } = beepsky;

  return <Box>{active ? <BotStatus /> : <BotList />}</Box>;
};

const BotList = (props) => {
  const { act, data } = useBackend();
  const { beepsky } = data;
  const { bots } = beepsky;

  return bots.map((b) => (
    <Box key={b.Name}>
      <Button content={b.Name} icon="cog" onClick={() => act('control', { bot: b.uid })} />
    </Box>
  ));
};

const BotStatus = (props) => {
  const { act, data } = useBackend();
  // Why are these things like 3 layers deep
  const { beepsky } = data;
  const { botstatus, active } = beepsky;

  const { mode, loca } = botstatus;

  return (
    <Section title={active}>
      {mode === -1 && (
        <Box color="red" bold>
          Waiting for response...
        </Box>
      )}
      <LabeledList>
        <LabeledList.Item label="Location">{loca}</LabeledList.Item>
        <LabeledList.Item label="Status">{mode}</LabeledList.Item>
        <LabeledList.Item label="Controls">
          <Button content="Go" icon="play" onClick={() => act('go')} />
          <Button content="Stop" icon="stop" onClick={() => act('stop')} />
          <Button content="Summon" icon="arrow-down" onClick={() => act('summon')} />
        </LabeledList.Item>
      </LabeledList>
    </Section>
  );
};

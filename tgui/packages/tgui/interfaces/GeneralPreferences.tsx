import { Button, Flex, LabeledList, Section } from 'tgui-core/components';

import { useBackend } from '../backend';
import { Window } from '../layouts';

type Perf = {
  name: string;
  description: string;
  uid: string;
  enabled: boolean | null; // Not all perf are strictly on/off.
  locked: boolean;
};

type Perfs = {
  perfsGeneral: Perf[];
  perfsLiving: Perf[];
  perfsGhost: Perf[];
  perfsAdmin: Perf[];
};

export const GeneralPreferences = (properties) => {
  const { act, data } = useBackend<Perfs>();
  const { perfsGeneral, perfsLiving, perfsGhost, perfsAdmin } = data;

  const categories = ['General Preferences', 'In-Round Preferences', 'Ghost Preferences', 'Admin Preferences'];

  return (
    <Window width={1000} height={1000}>
      <Window.Content scrollable>
        <Section>
          <Flex align="center" justify="center">
            <Flex.Item>
              <Button mx="5px" content="Undo" onClick={() => act('undo')} />
            </Flex.Item>
            <Flex.Item>
              <Button mx="5px" content="Save Setup" onClick={() => act('save')} />
            </Flex.Item>
            <Flex.Item>
              <Button mx="5px" content="Reset Setup" onClick={() => act('reset')} />
            </Flex.Item>
          </Flex>
        </Section>
        {categories.filter((C) => (
          <Section title={C} key={C}>
            {perfsGeneral.map((P) => (
              <Section
                title={P.name}
                key={P.uid}
                color={P.enabled ? 'good' : 'bad'}
                buttons={
                  <Button content={P.enabled ? 'Disable' : 'Enable'} onClick={() => act('toggle', { uid: P.uid })} />
                }
              >
                <LabeledList>
                  <LabeledList.Item label="Name">{P.name}</LabeledList.Item>
                  <LabeledList.Item label="Description">{P.description}</LabeledList.Item>
                </LabeledList>
              </Section>
            ))}
          </Section>
        ))}
      </Window.Content>
    </Window>
  );
};

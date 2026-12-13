import { Box, Button, Flex, Section, Stack } from 'tgui-core/components';

import { useBackend } from '../backend';
import { Window } from '../layouts';

type Pref = {
  name: string;
  description: string;
  path: string;
  category: number;
  special: boolean;
};

type Data = {
  allPrefs: Pref[];
  selectedPrefs: string[];
  lockedPrefs: string[];
};

export const GeneralPreferences = (properties) => {
  const { act, data } = useBackend<Data>();
  const { allPrefs } = data;

  const GENERAL = 1;
  const LIVING = 2;
  const GHOST = 3;
  const ADMIN = 4;

  const renderList = (allPrefs: Pref[], category: string) => (
    <>
      <Box>
        <Section align="center" title={category} key={category} />
      </Box>
      {allPrefs.map((P) => {
        const enabled = data.selectedPrefs.includes(P.path);
        const locked = data.lockedPrefs.includes(P.path);
        return (
          <Section
            title={P.name}
            key={P.path}
            buttons={
              <Button
                disabled={locked}
                content={P.special ? 'Edit' : enabled ? 'Disabled' : 'Enabled'}
                color={P.special ? null : enabled ? 'bad' : 'good'}
                tooltip={locked ? 'You do not have the required rights to change this setting.' : null}
                onClick={() => act('toggle', { path: P.path })}
              />
            }
          >
            {P.description}
          </Section>
        );
      })}
    </>
  );

  return (
    <Window width={820} height={810}>
      <Window.Content scrollable>
        <Section>
          <Flex direction="column" align="center" justify="center">
            <Flex.Item>
              <Button mx="5px" content="Save Setup" onClick={() => act('save')} />
            </Flex.Item>
            it takes some time to show the changes to Preferences
          </Flex>
        </Section>
        <Stack vertical>
          <Stack.Item>
            {renderList(
              allPrefs.filter((P) => P.category === GENERAL),
              'General Preferences'
            )}
          </Stack.Item>
          <Stack.Divider />
          <Stack.Item>
            {renderList(
              allPrefs.filter((P) => P.category === LIVING),
              'In-Round Preferences'
            )}
          </Stack.Item>
          <Stack.Divider />
          <Stack.Item>
            {renderList(
              allPrefs.filter((P) => P.category === GHOST),
              'Ghost Preferences'
            )}
          </Stack.Item>
          <Stack.Divider />
          <Stack.Item>
            {renderList(
              allPrefs.filter((P) => P.category === ADMIN),
              'Admin Preferences'
            )}
          </Stack.Item>
        </Stack>
      </Window.Content>
    </Window>
  );
};

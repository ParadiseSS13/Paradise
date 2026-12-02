import { Box, Button, Flex, Section, Stack } from 'tgui-core/components';

import { useBackend } from '../backend';
import { Window } from '../layouts';

type Perf = {
  name: string;
  description: string;
  path: string;
  category: number;
  special: boolean;
};

type Data = {
  allPerfs: Perf[];
  selectedPerfs: string[];
  lockedPerfs: string[];
};

export const GeneralPreferences = (properties) => {
  const { act, data } = useBackend<Data>();
  const { allPerfs } = data;

  const GENERAL = 1;
  const LIVING = 2;
  const GHOST = 3;
  const ADMIN = 4;

  const renderList = (allPerfs: Perf[], category: string) => (
    <>
      <Box>
        <Section align="center" title={category} key={category} />
      </Box>
      {allPerfs.map((P) => {
        const enabled = data.selectedPerfs.includes(P.path);
        const locked = data.lockedPerfs.includes(P.path);
        return (
          <Section
            title={P.name}
            key={P.path}
            buttons={
              <Button
                disabled={locked}
                content={P.special ? 'Edit' : enabled ? 'Disable' : 'Enable'}
                color={enabled ? 'bad' : 'good'}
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
        <Stack vertical>
          <Stack.Item>
            {renderList(
              allPerfs.filter((P) => P.category === GENERAL),
              'General Preferences'
            )}
          </Stack.Item>
          <Stack.Divider />
          <Stack.Item>
            {renderList(
              allPerfs.filter((P) => P.category === LIVING),
              'In-Round Preferences'
            )}
          </Stack.Item>
          <Stack.Divider />
          <Stack.Item>
            {renderList(
              allPerfs.filter((P) => P.category === GHOST),
              'Ghost Preferences'
            )}
          </Stack.Item>
          <Stack.Divider />
          <Stack.Item>
            {renderList(
              allPerfs.filter((P) => P.category === ADMIN),
              'Admin Preferences'
            )}
          </Stack.Item>
        </Stack>
      </Window.Content>
    </Window>
  );
};

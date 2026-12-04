import {
  LabeledList,
  Section,
  Stack,
  ImageButton,
} from 'tgui-core/components';

import { useBackend } from '../backend';
import { Window } from '../layouts';


type Module = {
  name: string;
  description: string;
  cost: number;
  path: string;
  icon_state: string;
};

type Data = {
  allModules: Module[];
  selectedModules: string[];
  power: number;
};

export const MalfModuleMenu = () => {
  const { act, data } = useBackend<Data>();
  const { allModules, power, selectedModules } = data;

  const renderlist = (modules: Module[]) => (
    <>
      {modules.map((M) => {
        const locked = M.cost > power;

        return (
          <ImageButton
            fluid
            key={M.path}
            title={`${M.name} (${M.cost})`}
            disabled={locked}
            tooltip={locked ? 'Insufficient processing power' : null}
            dmIcon={'icons/mob/actions/actions.dmi'}
            dmIconState={M.icon_state}
            onClick={() => act('purchase', { path: M.path })}
          >
            {M.description}
          </ImageButton>
        );
      })}
    </>
  );

  return(
    <Window width={800} height={550}>
      <Window.Content scrollable>
        <Stack fill vertical>
          <Section title="Malf Module Menu">
            <LabeledList>
              <LabeledList.Item label="Available processing power">{power}</LabeledList.Item>
            </LabeledList>
          </Section>
          <Section title="Modules">
            {renderlist(allModules.filter((M) => !selectedModules.includes(M.path)))}
          </Section>
        </Stack>
      </Window.Content>
    </Window>
  );
};

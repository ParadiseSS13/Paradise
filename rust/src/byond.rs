use byondapi::sys::{ByondValueData, CByondValue};
use byondapi::value::types::ValueType;
use byondapi::value::ByondValue;

/// Makes a BYOND string from Rust text.
/// Don't use ByondValue::new_str for this. It adds an extra reference and the string never gets freed.
pub(crate) fn new_str<S: Into<Vec<u8>>>(text: S) -> Result<ByondValue, byondapi::Error> {
    let mut value = ByondValue::null();
    value.set_str(text)?;
    Ok(value)
}

/// Makes a BYOND number without a call into BYOND.
pub(crate) fn num(value: f32) -> ByondValue {
    ByondValue(CByondValue {
        type_: ValueType::Number as u8,
        junk1: 0,
        junk2: 0,
        junk3: 0,
        data: ByondValueData { num: value },
    })
}

/// Makes a BYOND list holding these values.
/// Faster than ByondValue::try_from on a slice. That one fills the list with nulls before writing the values.
pub(crate) fn new_list(values: &[ByondValue]) -> Result<ByondValue, byondapi::Error> {
    let list = ByondValue::new_list()?;
    list.write_list(values)?;
    Ok(list)
}

/// Makes a BYOND list of numbers and turfs, for the big lists MILLA hands back.
/// BYOND doesn't count references to numbers or turfs, so we don't release them one call at a time.
/// Never pass strings, lists or datums here. They would never get freed.
pub(crate) fn new_plain_list(values: Vec<ByondValue>) -> Result<ByondValue, byondapi::Error> {
    let list = new_list(&values)?;
    values.into_iter().for_each(std::mem::forget);
    Ok(list)
}

/// Fills an existing BYOND list with numbers and turfs. Same rules as new_plain_list.
pub(crate) fn write_plain_list(
    list: &ByondValue,
    values: Vec<ByondValue>,
) -> Result<(), byondapi::Error> {
    list.write_list(&values)?;
    values.into_iter().for_each(std::mem::forget);
    Ok(())
}

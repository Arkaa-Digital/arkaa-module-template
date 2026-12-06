import { Component } from '@angular/core';

@Component({ selector: 'arkaa-sample-widget', template: '<h2>Sample Module</h2>' })
export class SampleWidget {}

export const REMOTE_WIDGETS = { sample: SampleWidget };

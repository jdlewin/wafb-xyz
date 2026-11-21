import { defineCollection, z } from 'astro:content';

const essays = defineCollection({
  type: 'content',
  schema: z.object({
    title: z.string(),
    date: z.string(),
    publish: z.boolean(),
    pullquote: z.string().optional(),
    description: z.string().optional(),
    /* Optional topic chip — an area of interest, NOT publication status.
       Rendered as the rail's chip on the matching entry and as the badge on
       that post's page; entries without it render no chip. */
    topic: z.string().optional(),
  }),
});

export const collections = { essays };

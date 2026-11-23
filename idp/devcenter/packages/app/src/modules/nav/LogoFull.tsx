import React from 'react';
import { makeStyles } from '@material-ui/core/styles';

const useStyles = makeStyles({
  text: {
    fill: '#7df3e1', // Pure white, matching the original Backstage text
    fontFamily: 'Helvetica, Arial, sans-serif',
    fontWeight: 900,
    fontSize: '24px',
    letterSpacing: '1px',
  },
  accent: {
    fill: '#7df3e1', // The classic Backstage mint/cyan brand color
    fontWeight: 400,
    fontSize: '16px',
  }
});

export const LogoFull = () => {
  const classes = useStyles();
  return (
    <svg width="200" height="30" viewBox="0 0 200 30" xmlns="http://www.w3.org/2000/svg">
      <text x="0" y="24" className={classes.text}>
         DevCenter <tspan className={classes.accent}>- IDP</tspan>
      </text>
    </svg>
  );
};